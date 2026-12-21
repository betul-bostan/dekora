# Big-LaMa koltuk kaldırma deneyi

04 — Mekân Analizi ile 05 — Organizasyonunu Tasarla arasındaki arka plan
kalitesi için yerel deney. Girdi, `raw/R01.jpg` ve `raw/R02.jpg` dosyalarının
EXIF yönü uygulanmış RGB pikselleridir.

## Kaynaklar ve yöntem

- Kod: [advimman/lama](https://github.com/advimman/lama/tree/786f5936b27fb3dacd2b1ad799e4de968ea697e7),
  Git revizyonu `786f5936b27fb3dacd2b1ad799e4de968ea697e7`.
- Ağırlık: [proje README'sinin işaret ettiği Places2 Big-LaMa arşivi](https://huggingface.co/smartywu/big-lama/resolve/main/big-lama.zip).
  Arşiv SHA-256 `f1b358ca24093b93a106183b98a3dea6e8ed09f3b43ea7251eb2c81e7b4575f6`.
  İçindeki `models/best.ckpt` SHA-256
  `fccb7adffd53ec0974ee5503c3731c2c2f1e7e07856fd9228cdcc0b46fd5d423`.
- Koltuk ve yastıkların silüeti elle çokgen olarak çizildi. Temas
  gölgesi ve kenarlar için kontrollü pay eklendi. 1200 piksel genişliğindeki
  referansta kenar payı 5 piksel, yumuşatma parametresi 1,4 pikseldir.
  Öndeki vazo, çiçek ve sehpalar için çizilen koruma bölgeleri maskeden çıkarıldı.
- Resmî FFC üreticisi, checkpoint yapılandırması ve ağırlıkları ile
  `strict=True` yüklenir. RGB ve maske 1280 piksel uzun kenara taşınır,
  model girdisi sekizin katına tamamlanır. Tahmin kırpılıp özgün boyuta
  geri ölçeklenir ve yumuşak maske ile kaynak görüntüye birleştirilir.
- Çıktı PNG'sinde birleşim maskesinin dışında kalan tüm RGB değerleri
  kaynakla bire bir karşılaştırılır. Görsel değerlendirme için ayrı JPEG
  karşılaştırma dosyasında orijinal, model maskesi ve sonuç yan yana gösterilir.

Çalıştırma komutu, proje kökünden:

```sh
experiments/room-analysis/output/lama-sofa/.runtime/venv-x86/bin/python \
  experiments/room-analysis/run_lama_sofa.py
```

Çalışan ortam Apple Silicon Mac'te ayrı Python 3.11.7 x86_64/Rosetta
venv'idir. PyTorch 2.2.2, NumPy 1.26.4, Pillow 10.2.0, Lightning 2.5.5,
TorchMetrics 1.4.3, Kornia 0.7.4 ve OmegaConf 2.3.0 kullanıldı. PyTorch ve
başlangıç paketleri mevcut yerel ortamdan kopyalandı. Yeni paketler yalnız
deney ortamına kuruldu. Ölçüm CPU'da dört PyTorch iş parçacığıyla yapıldı.
Tek seferlik model hazırlığı 112,281 sn sürdü ve ilk yardımcı modül
yüklemelerini içerdi. İlk yüklemede Matplotlib font önbelleği uyarısı verdi,
ardından geçici dizine geçerek devam etti.

## Sonuçlar

Her iki fotoğrafın EXIF yönü 1 idi. Kaydedilen kayıpsız sonuçlarda boyut
eşleşmesi ve maske desteği dışında RGB eşitliği doğrulandı.

| Fotoğraf | Kayıpsız sonuç boyutu | Model çıkarımı | Görsel hazırlama, çıkarım, yazma ve kontrol toplamı |
|---|---:|---:|---:|
| R01 | 3300 × 2203 | 49,203 sn | 65,037 sn |
| R02 | 7342 × 4900 | 53,142 sn | 94,334 sn |

- **R01:** Koltuğun büyük bölümü kayboldu. Lambader yanında koltuğu andıran
  mavi-gri parça kaldı. Cam sehpa yansımalarında eski desen görünüyor.
  Duvar–zemin hattı yer yer bulanık, sol altta gölge izi var.
- **R02:** Koltuk ve yastıklar kayboldu, iki sehpa korundu. LaMa arka paneli
  aşağı doğru uzatıp düz gri bir blok üretti. Parke çizgileri ve gölge bu
  bloğun altında kesiliyor. Sonuçtaki örtülü bölgeler model tahminidir.

Her oda için `output/lama-sofa/R01` veya `output/lama-sofa/R02` altında
`comparison.jpg`, tam boyutlu `inpainted.png`, `original.png`, elle çizilen
`hand_mask.png`, genişletilmiş `model_mask.png` ve birleştirme
`blend_mask.png` bulunur. Ölçümler `output/lama-sofa/run.json` dosyasındadır.
