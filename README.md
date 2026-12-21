# DEKORA

DEKORA, etkinlik dekorlarını düzenlemek, tasarımları yerel olarak kaydetmek ve
desteklenen Android cihazlarda ARCore ile önizlemek için bir Flutter uygulamasıdır.

## Android'de çalıştırma

Flutter SDK, Android SDK ve JDK 21 ile proje kökünde çalıştırın:

```sh
flutter pub get
flutter run -d ANDROID_CIHAZI
```

Mekân analizi ve fotoğraftan ürün çıkarımı için yerel Python servisi gerekir.
Bağımlılıklar, model hazırlığı ve USB bağlantısı
[oda analizi belgelerinde](experiments/room-analysis/README.md) açıklanır.
Model ağırlıkları ve yerel deney girdileri ayrı hazırlanır.

## Lisans bilgileri

- Birlikte dağıtılan `ar_flutter_plugin_plus` 1.1.3 kaynakları MIT lisansını ve
  bildirimini içerir. [Lisans](third_party/ar_flutter_plugin_plus/LICENSE)
  · [Yerel değişiklikler](third_party/ar_flutter_plugin_plus/DEKORA.md)
- Altın pano, Kasyap'ın *Wedding Stage.jpg* fotoğrafından türetilmiş CC BY-SA
  4.0 kesitidir. [Kaynak ve değişiklik bilgisi](assets/decor/ATTRIBUTION.md)
- Arayüz referansları ve görünen dekor varlıklarının kaynak durumu
  [görsel kaynak notlarında](docs/gorsel-kaynaklari.md) açıklanır.
- SegFormer ve Ultralytics modelleri ayrı lisans koşullarına tabidir.
  [Model lisans notları](experiments/room-analysis/REPORT.md#kapsam-ve-modeller)
