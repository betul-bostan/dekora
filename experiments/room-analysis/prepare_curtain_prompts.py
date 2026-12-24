"""Apple'ın resmî MobileCLIP-B-LT OpenCLIP metin ağırlıklarından YOLOE profili."""
import argparse
import json
from pathlib import Path

import numpy as np
import torch
from transformers import CLIPTextConfig, CLIPTextModelWithProjection, CLIPTokenizerFast
from ultralytics import YOLOE

from curtain_analysis import EMBEDDINGS, NAMES, TEXT_WEIGHT
from decor_analysis import DECOR_EMBEDDINGS, DECOR_NAMES, LEGACY_EMBEDDINGS, LEGACY_NAMES


def load_text_weights(source: Path):
    # SafeTensors başlığından sadece metin kulesini oku. Görsel kule bu
    # yöntemde kullanılmaz ve diskte tamamlanmış olması gerekmez.
    with source.open("rb") as asset:
        header_length = int.from_bytes(asset.read(8), "little")
        header = json.loads(asset.read(header_length))
        weights = {}
        for name, data in header.items():
            if not name.startswith("text."):
                continue
            start, end = data["data_offsets"]
            if data["dtype"] != "F32":
                raise ValueError("Beklenmeyen MobileCLIP metin tensörü türü.")
            asset.seek(header_length + 8 + start)
            values = np.fromfile(asset, dtype="<f4", count=(end - start) // 4)
            weights[name[5:]] = torch.from_numpy(values.reshape(data["shape"]))
    return weights


def prepare(source: Path, tokenizer: Path, names=NAMES, destination=EMBEDDINGS):
    original = load_text_weights(source)
    config = CLIPTextConfig(
        hidden_size=512, intermediate_size=2048, projection_dim=512,
        num_hidden_layers=12, num_attention_heads=8, hidden_act="gelu",
        eos_token_id=49407,
    )
    encoder = CLIPTextModelWithProjection(config).eval()
    mapped = {}
    for key in ("positional", "token"):
        mapped[f"text_model.embeddings.{key.replace('positional', 'position')}_embedding.weight"] = (
            original["positional_embedding" if key == "positional" else "token_embedding.weight"]
        )
    mapped["text_projection.weight"] = original["text_projection"].T
    for suffix in ("weight", "bias"):
        mapped[f"text_model.final_layer_norm.{suffix}"] = original[f"ln_final.{suffix}"]
        for index in range(config.num_hidden_layers):
            src = f"transformer.resblocks.{index}"
            dst = f"text_model.encoder.layers.{index}"
            for left, right in (
                ("ln_1", "layer_norm1"), ("ln_2", "layer_norm2"),
                ("mlp.c_fc", "mlp.fc1"), ("mlp.c_proj", "mlp.fc2"),
                ("attn.out_proj", "self_attn.out_proj"),
            ):
                mapped[f"{dst}.{right}.{suffix}"] = original[f"{src}.{left}.{suffix}"]
            qkv = original[f"{src}.attn.in_proj_{suffix}"].chunk(3)
            for proj, tensor in zip(("q", "k", "v"), qkv):
                mapped[f"{dst}.self_attn.{proj}_proj.{suffix}"] = tensor
    encoder.load_state_dict(mapped)
    tokens = CLIPTokenizerFast(tokenizer_file=str(tokenizer))
    ids = tokens(list(names), padding=True, return_tensors="pt").input_ids
    model = YOLOE(TEXT_WEIGHT)
    model.model.eval()
    with torch.inference_mode():
        vectors = torch.nn.functional.normalize(encoder(input_ids=ids).text_embeds, dim=-1)
        embeddings = model.model.model[-1].get_tpe(vectors.unsqueeze(0)).cpu()
    torch.save({"names": list(names), "embeddings": embeddings}, destination)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("safetensors", type=Path)
    parser.add_argument("tokenizer", type=Path)
    parser.add_argument("--decor", action="store_true", help="Ek dekor için ayrı istem profili hazırla.")
    args = parser.parse_args()
    if args.decor:
        if not LEGACY_EMBEDDINGS.is_file():
            prepare(args.safetensors, args.tokenizer, LEGACY_NAMES, LEGACY_EMBEDDINGS)
        prepare(args.safetensors, args.tokenizer, DECOR_NAMES, DECOR_EMBEDDINGS)
    else:
        prepare(args.safetensors, args.tokenizer)
