# DEKORA AR teknik araştırması

> **Tarihsel deney kaydı — 19 Ekim 2026.** Aşağıdaki aday değerlendirmesi ilk
> seçim öncesine aittir. Güncel kodda `ar_flutter_plugin_plus 1.1.3` ile ARCore
> akışı ve editör kompozisyonunun düzlem anchor'ına eklenmesi bulunur; ancak
> aynalama ve tam Samsung A50 kabulü hâlâ açıktır. Eski sürüm ve cihaz notları
> araştırma izi olarak korunmuştur.

Tarih: 19 Ekim 2026

## Cihaz sonucu

- Google'ın güncel ARCore destekli cihazlar listesinde **Samsung Galaxy A50** yer alıyor. Liste bu model için 1080p, 720p ve 480p GPU doku çözünürlüklerini belirtiyor.
- Google listesi Galaxy A50'nin bölgesel model kodlarını ayrı satırlarda yayımlamıyor. Bağlı cihazda ADB ile `ro.product.model=SM-A505F` ve `ro.product.device=a50` doğrulandı.
- Bağlı cihazda Google Play Services for AR (`com.google.ar.core`) kurulu. Gözlenen sürüm `1.54.260890083`.
- Telefon Android 11 / API 30 kullanıyor. Google'ın cihaz listesinde Galaxy A50 için ayrı bir minimum sürüm notu bulunmadığından genel Android 7.0+ koşulunu karşılıyor.

Sonuç: SM-A505F, Google'ın desteklediği Galaxy A50 ailesine ait ve fiziksel cihazda ARCore hizmeti mevcut. Yine de gerçek uygulama uyumluluğu seçilecek Flutter eklentisiyle yapılacak küçük bir yüzey algılama/anchor denemesiyle doğrulanmalı.

## Flutter entegrasyonu adayları

Google, Flutter için resmî bir ARCore SDK yayımlamıyor. Bu nedenle Flutter seçenekleri topluluk eklentileridir ve doğrudan ana uygulamaya eklenmeden ayrı bir teknik denemede sınanmalıdır.

1. **ar_flutter_plugin_plus 1.1.3**: Android/ARCore ve iOS/ARKit desteği, Dart 3 uyumluluğu ve MIT lisansı var. Doğrulanmış bir pub.dev yayıncısı bulunuyor. İlk teknik deneme için en dengeli adaydır.
2. **arcore_flutter_plus 1.0.2**: Android odaklı, Flutter 3.x ve güncel Android SDK desteği iddia ediyor; MIT lisanslı. Ancak yayıncısı doğrulanmamış ve kullanım tabanı küçük. Android'e özel yedek aday olarak değerlendirilebilir.
3. Eski `ar_flutter_plugin` ve `arcore_flutter_plugin` sürümleri uzun süredir güncellenmediği için doğrudan tercih edilmemeli.

Hiçbir aday henüz DEKORA'ya eklenmedi. Seçimden önce örnek projenin Flutter 3.47.7, Dart 3.13.5, Gradle/Java 21 ve SM-A505F ile derleme/çalışma testi yapılmalı.

## Erken AR deneme planı

1. Ana uygulamadan ayrı bir deney dalında/projesinde aday eklentiyi kur.
2. Çalışma zamanında ARCore kullanılabilirlik kontrolü yap; desteklenmeyen cihazda editörü açık tutup açıklayıcı AR uyarısı göster.
3. Kamera iznini iste ve yatay/dikey yüzey algılamayı doğrula.
4. Algılanan yüzeye tek bir basit düzlemsel dekor veya test GLB'si anchor ile yerleştir.
5. Kamera hareket ederken nesnenin mekâna sabit kaldığını gözlemle.
6. Yerleştirme, taşıma ve ölçeklendirme davranışlarını SM-A505F üzerinde ölç; çökme, kare hızı ve takip kaybını kaydet.
7. A50 üzerinde eklenti kaynaklı uyumsuzluk çıkarsa aynı denemeyi Google'ın güncel listesindeki Depth API destekli başka bir Android cihazda tekrarla. Bu durum AR kapsamını kaldırmaz.

İlk AR sürümünde 2B kompozisyon düzlemsel bir varlık olarak ele alınabilir. Bu, gerçek 3B geometri veya kesin fiziksel ölçü garantisi olarak sunulmamalıdır.

## Kaynaklar

- Google ARCore destekli cihazlar: https://developers.google.com/ar/devices
- Google ARCore geliştirme ortamları ve temel yetenekler: https://developers.google.com/ar/develop
- ar_flutter_plugin_plus: https://pub.dev/packages/ar_flutter_plugin_plus
- arcore_flutter_plus: https://pub.dev/packages/arcore_flutter_plus
