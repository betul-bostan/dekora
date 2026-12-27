# DEKORA kurulum ve kullanım kılavuzu

## Mac analiz servisi

Flutter, Android SDK Platform Tools, JDK ve Python 3.11 gereklidir. SegFormer-B0, YOLO11n, YOLOE-11s ve SAM ViT-B ağırlıkları APK'ya dahil değildir. [Model hazırlama notlarında](../experiments/room-analysis/README.md) SegFormer revizyonu, YOLOE ve MobileCLIP dosyaları ile perde ve dekor istemlerinin hazırlanması açıklanır. YOLO11n yerel ağırlığı `experiments/room-analysis/weights/yolo11n.pt` yolunda olmalıdır. SAM ViT-B, `facebook/sam-vit-base` modelinin `70c1a07f894ebb5b307fd9eaaee97b9dfc16068f` revizyonunu `experiments/photo-extraction/output/02_sag_avize_sam_v1/model-cache` dizininden çevrimdışı okur. Model önbelleğini hazırlarken aynı revizyon ve dizini kullanın.

Proje kökünden, mevcut hazır Python ortamınız varsa onu seçin. Yeni ortam için:

```sh
cd experiments/room-analysis
python3.11 -m venv .venv
.venv/bin/python -m pip install -r requirements-experiment.txt
HF_HUB_OFFLINE=1 .venv/bin/python -m uvicorn service:app --host 127.0.0.1 --port 8767
```

Model dosyalarını çevrimdışı başlatmadan önce hazırlayın. Servisi açık bırakın. İkinci terminalden sağlık ve USB yönlendirmesini kontrol edin:

```sh
curl --fail http://127.0.0.1:8767/health
adb devices
adb reverse tcp:8767 tcp:8767
adb reverse --list
```

USB hata ayıklamasını açın ve yalnızca kendi Mac'inizin bağlantı isteğini onaylayın. Birden fazla cihaz varsa komutları `adb -s SERI` ile çalıştırın. USB bağlantısı değişirse yönlendirmeyi yeniden kurun. Sağlık uç noktası temel modelleri raporlar. YOLOE ve SAM'i doğrulamak için bir fotoğraf analizi ve parça çıkarımı yapın.

## APK

Teslim APK'sı ARM64 Android içindir. `com.example.dekora.delivery` kimliği mevcut `com.example.dekora` kaydından ayrı depolanır. Kurulumdan önce eski uygulamayı kaldırmanız gerekmez. Bu paket mevcut geliştirme anahtarıyla imzalanmış bir Android release derlemesidir.

```sh
adb install -r /tam/yol/dekora-a50-release-arm64.apk
adb shell am start -n com.example.dekora.delivery/com.example.dekora.MainActivity
```

Yeniden üretmek için proje kökünden:

```sh
flutter pub get
DEKORA_ISOLATED_RELEASE=1 flutter build apk --release --target-platform android-arm64 \
  --dart-define=ROOM_ANALYSIS_URL=http://127.0.0.1:8767
```

Release sürümünde açık HTTP yalnız telefonun geri döngü adresinde kullanılır. Mac'in servisini internete açmayın.

## Kullanım

- **Müşteri** → **Mekânını Ekle** → fotoğraf ve isteğe bağlı cm ölçüleri → **Mekânı Analiz Et**. Duvar, zemin ve eşya işaretlerini kontrol edin. **Sonucu Düzelt** ile eksik nesneyi seçin. **Bu Mekânla Tasarla** ile dekor ekleyin. **Akıllı Öneriler** ve **Tasarım Özeti** üzerinden yerleşimi inceleyin. **Kaydet** sonrası **Tasarımlarım** üzerinden tekrar açın.
- **Evimde Gör** → **AR** → kamera izni verin → dokulu ve aydınlık bir zemini tarayın → mavi rehberli yüzeye dokunun. Dekor yerleşmeden önce kayıt düğmesi etkin değildir.
- **Organizatör** → **Fotoğraftan Ürün Ekle** → fotoğraf ve etkinlik seçin → **Parçaları Bul** → kesiti onaylayın. Ad, kategori, ölçü, fiyat, stok ve renk seçeneklerini girip **Kataloğa Ekle** ile kaydedin.

## Sınırlılıklar

İnce nesne sınırları veya benzer renkli bölgeler otomatik ayrılmayabilir. Boş mekân üretimi örtülü dokuyu tahmin eder. R07 Salon fotoğrafında yeterli kesintisiz zemin örneği bulunmadığı için boş mekân üretimi reddedildi ve özgün fotoğrafla editöre dönüş çalıştı. Kullanıcı bu sınırlılığı kabul etti. Ölçü ve fiyatların tahmini olanlarını gerçek ölçü ya da firma teklifi olarak kullanmayın.

[G19 ölçümleri ve fiziksel kabul kaydı](teslim-oncesi-rapor.md) deney sürelerini donanım ve kapsamına göre listeler. Güncel AR yüzey bulma hızı için karşılaştırmalı fiziksel örnekler, A50 renk dönüşümünün kare süreleri ve model aşamalarının ayrı ölçülmediği istekler açık ölçüm kalemleridir.
