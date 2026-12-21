# DEKORA — bağımsız AR teknik deneme raporu

> **Tarihsel deney kaydı — 19 Ekim 2026.** Bu belge bağımsız test küpü
> deneyini anlatır; güncel `feature/evimde-gor-v1` dalındaki editör
> kompozisyonu, sonraki görünürlük çalışmaları veya bugünkü kabul durumunu
> temsil etmez. Yararlı cihaz, sürüm, hata ve yaşam döngüsü bilgileri tarihsel
> kanıt olarak korunmuştur.

Tarih: 19 Ekim 2026  
Dal: `experiment/arcore-sm-a505f`

## Deney kapsamı

Bu çalışma tamamlanmış bir DEKORA özelliği değildir. Ana editörden bağımsız olarak `lib/ar_experiment_main.dart` giriş noktasıyla çalışır. Ana `lib/main.dart` ve editör yapısı değiştirilmemiştir.

Amaç, Samsung Galaxy A50 üzerinde şu zinciri fiziksel olarak sınamaktır:

1. ARCore desteğini ve servis durumunu çalışma anında kontrol etme,
2. kullanıcı denemeyi başlatınca kamera izni isteme,
3. yatay yüzeyleri görselleştirme,
4. yüzeye dokunarak tek nesne ve plane anchor oluşturma,
5. kamera hareket ederken nesnenin dünya konumunu korumasını gözleme,
6. yerleştirmeyi sıfırlama ve oturumdan çıkarken kaynakları serbest bırakma.

## Kullanılan teknoloji

- `ar_flutter_plugin_plus: 1.1.3`
- Eklentinin Android tarafında kullandığı ARCore: `com.google.ar:core:1.52.0`
- `permission_handler: 12.0.3`
- `vector_math: 2.4.0`
- Lisans: eklenti MIT

Eklenti Android'de API 24+, Java 17 ve Kotlin 2.0 hedefliyor. Projenin güncel Gradle yapısında derlenebilmesi için eklentinin istediği JDK 17, mevcut JDK 21'in yanına kuruldu. Flutter'ın JDK 21 ayarı değiştirilmedi.

Flutter 3.47.7, eklentinin kendi Kotlin Gradle Plugin'ini uyguladığı ve ileride Built-in Kotlin'e taşınması gerektiği uyarısını veriyor. Bu bugün derlemeyi engellemiyor fakat ana ürüne entegrasyondan önce yeniden değerlendirilmesi gereken bakım riskidir.

## Deneme nesnesi

`assets/ar/test_cube.gltf` içinde yerel, internetsiz ve unlit altın renkli bir test küpü bulunur.

- Geometri boyutu: **0,20 × 0,20 × 0,20 metre**
- Eklenti ölçek katsayısı: `1.0`
- Kullanım amacı: yalnızca anchor ve takip davranışını görünür kılmak
- Gerçek DEKORA ürünü veya ölçü doğruluğu garantisi değildir.

## Uygulanan güvenlik ve yaşam döngüsü davranışları

- ARCore desteği, Android `ArCoreApk.checkAvailabilityAsync` ile AR görünümü oluşturulmadan kontrol edilir.
- ARCore kurulumu/güncellemesi, eklentinin `requestInstall` akışına bırakılır.
- Kamera izni sadece kullanıcı “AR denemesini başlat” düğmesine dokununca istenir.
- Reddedilen ve kalıcı reddedilen izin için Türkçe açıklama gösterilir; kalıcı rette uygulama ayarlarına bağlantı sunulur.
- AR, uygulama manifestinde `optional` tanımlıdır.
- Eklentinin eklediği ve bu deneyde gerekmeyen hassas konum izni manifest birleştirmesinde kaldırılır.
- Kapatma, Android geri hareketi ve widget yaşam döngüsünde AR oturumu `dispose` edilir.

## Otomatik kontroller

- `flutter analyze`: başarılı.
- Mevcut editör testleri: 12/12 başarılı.
- AR hedefli debug Android APK: başarılı.
- Samsung SM-A505F üzerine kurulum ve başlatma: başarılı.
- Açılışta uygulama süreci çalışıyor ve fatal hata yok.
- Açılışta kamera izni verilmemiş durumda; izin erken istenmiyor.

Yüzey algılama kalitesi ve anchor kararlılığı otomatik testle doğrulanmış sayılmamıştır. Bunlar fiziksel cihazda kullanıcı gözlemi gerektirir.

## Fiziksel kabul deneyi

1. İyi aydınlatılmış, dokulu bir masa veya zemin seç.
2. “AR denemesini başlat”a dokunup kamera iznini ver.
3. Telefonu yüzeye paralel ve yavaşça hareket ettir; gösterilen yatay düzlemi bekle.
4. Düzleme bir kez dokun ve altın küpü yerleştir.
5. Telefonu yaklaşık 50 cm yana taşı, sonra nesneye yaklaş ve uzaklaş.
6. Küp ekran koordinatında sabit kalmamalı; aynı fiziksel noktada kalırken perspektifi ve ekrandaki konumu değişmeli.
7. “Yerleştirmeyi sıfırla” ile küpü kaldırıp yeniden yerleştir.
8. Çarpı veya Android geri hareketiyle çık; kameranın serbest kaldığını başka bir kamera uygulamasını açarak kontrol et.

Başarı kararı, bu fiziksel denemenin sonucundan sonra verilmeli; bu dal henüz `main` dalına birleştirilmemelidir.
