# G09 · Birleşik dekor maskesiyle Big-LaMa

## Kaynaklar ve koşullar

Kod ve daha önce indirilen Places2 Big-LaMa ağırlığı Apache-2.0 lisanslı olarak yayımlanıyor. Mevcut resmî kaynak revizyonu `786f5936b27fb3dacd2b1ad799e4de968ea697e7`. Checkpoint SHA-256 değeri `fccb7adffd53ec0974ee5503c3731c2c2f1e7e07856fd9228cdcc0b46fd5d423`. [LaMa kaynak lisansı](https://github.com/advimman/lama/blob/786f5936b27fb3dacd2b1ad799e4de968ea697e7/LICENSE) · [Resmî çıkarım ve ağırlık bağlantısı](https://github.com/advimman/lama#inference) · [Places2 Big-LaMa model kartı](https://huggingface.co/smartywu/big-lama)

Deney Mac ARM64 CPU’da PyTorch 2.7.1 ile yerel çalıştırıldı. Ağırlık yeniden indirilmedi. Ayrı deney ortamında OmegaConf 2.3.0, Kornia 0.7.4 ve PyTorch Lightning 2.5.5 kuruldu. MPS veya A50 üzerinde model çıkarımı ölçülmedi.

R02, R05 ve R06’nın özgün dosyalarından üretilmiş, EXIF yönü uygulanmış analiz görüntüleri kullanıldı. `results.json` özgün dosyaların hash’lerini içerir. SegFormer’in dekor sınıfları, mevcut YOLOE silüetleri, algılanmış perdeler ve YOLO kutularıyla yönlendirilen mevcut SAM kesitleri birleştirildi. SAM ekleme için kutu içinde yeterli kapsama ve maske güveni arandı. Saf dikdörtgen kutular doğrudan silme maskesi olarak kullanılmadı. Birleşik maske dışında kalan pikseller çıktı PNG’sinde kaynakla birebir eşleşti. Gizli duvar ve zemin, model tahminidir.

Önceki `output/lama-sofa/.runtime/` içinde resmî kaynak ve ağırlık hazır olmalı. Önceden oluşturulmuş servis çıktılarıyla proje kökünden yeniden çalıştırma:

```sh
<arm64-python> experiments/room-analysis/lama_room_preview.py \
  experiments/room-analysis/output/g09-lama \
  R02=<R02-analiz-klasörü> R05=<R05-analiz-klasörü> R06=<R06-analiz-klasörü>
```

Her klasörde `comparison.jpg`, `mask.png` ve `lama.png` bulunur. Çıktılar, özgün fotoğraflar ve ağırlıklar Git dışında kalır.

## Görsel kabul

| Girdi | Birleşik maske | SAM kutu kesitleri | Maske / çıkarım / toplam | Görsel değerlendirme |
| --- | ---: | ---: | --- | --- |
| R02 · Salon | %24,06 | 7/7 | 10,29 / 69,82 / 81,78 sn | Koltuk ve sehpalar büyük ölçüde kaldırıldı. Sehpa ayaklarının izleri, parkede kopuk çizgiler ve koltuk arkasında yapay gri blok kaldı. |
| R05 · Kına | %43,05 | 5/5 | 18,33 / 97,25 / 116,75 sn | Koltuk ve başlıca dekorların bir bölümü kaldırıldı. Geniş koyu bir yüzey, stand silüetleri ve ışık izleri kaldı. Duvar ile zemin arasındaki geçiş doğal görünmedi. |
| R06 · Düğün | %45,99 | 11/11 | 14,93 / 111,09 / 126,40 sn | Koltuk, sandalyeler, çiçek kemeri ve avize kaldırıldı. Arkada perdeyi andıran geniş bir yüzey, zeminde stand çizgileri ve ışık yansımaları kaldı. |

Big-LaMa yükleme süresi ayrı ölçüldü ve 58,27 saniye sürdü. Tablodaki alan yüzdesi görüntüde silinmesi istenen piksel payıdır. SAM sayıları geometrik kontrolden geçen kesitleri gösterir. Görsel kabulü üç örnekte de başarısız. Çıktıların başarılı önizleme olarak sunulabilmesi için gizli duvar ve zeminin geometri ve doku bütünlüğü sağlanmalı.

LaMa servis akışına alınmadı. Port 8767’de çalışan servis üç analiz için de otomatik boş mekân isteğini HTTP 422 ve Türkçe açıklamayla yanıtladı. 04’teki **Orijinal Fotoğrafla Devam Et** seçeneği üzerinden mevcut 05 editörüne geçiş korunuyor. Ürün ekleme ve fiziksel A50 kabulü bu deneyde ölçülmedi.
