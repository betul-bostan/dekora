# DEKORA teslim öncesi kontrolü

G01–G18 kullanıcı onayıyla kapandı. Bu belge G19–G21 için ölçüm kaynaklarını, masaüstünde doğrulanan davranışları ve yeni fotoğraflarla A50 kontrolünü kaydeder.

## G19 — Performans ve sınırlar

| Bileşen | Ölçüm | Başarı ve sınır |
|---|---|---|
| SegFormer-B0 ADE20K `nvidia/segformer-b0-finetuned-ade-512-512`, rev. `489d5cd81a0b59fab9b7ea758d3548ebe99677da` | R01–R03 Mac CPU çıkarım ve son işlem 2,22 / 4,89 / 2,39 sn | EXIF sonrası koordinat ve maske boyutları doğrulandı. Ayna, kapı ve mobilya sınırları karışabiliyor. |
| YOLO11n COCO `yolo11n.pt`, Ultralytics 8.3.235 | Aynı G05 örneklerinde 1,12 / 3,12 / 1,10 sn | Kutular fotoğraf sınırlarını korudu. Berjerin ayrı sınıfı yok. Özel dekorların bir kısmı ek profil veya elle seçim gerektiriyor. |
| YOLOE `yoloe-11s-seg.pt`, yerel dekor istemleri | G06 servisinde Salon / Kına / Düğün ek YOLOE 8,85 / 3,89 / 3,78 sn. Rosetta CPU, tek istekler. Salon ölçümü derlemeyle çakıştı. | Sehpa ve avize gibi ek adaylar bulunabildi. Tül, fener ve benzer dekorlar her karede bulunmuyor. |
| SAM ViT-B `facebook/sam-vit-base`, rev. `70c1a07f894ebb5b307fd9eaaee97b9dfc16068f` | Aynı üç örneğin otomatik SAM HTTP isteği 86,23 / 51,57 / 56,27 sn. İki alanlı Kına perde isteği 56,16 sn. | Uçtan uca süre tespit ve hazırlığı da içeriyor. Görünür parçalar şeffaf kesiliyor. İnce kenarlar kaçabiliyor. |
| Bölgesel renk dönüşümü, Flutter `decor_recolor.frag` | Mac Flutter test motoru, Kına Pileli Bordo Fon, krem, 320 × 220. Widget kurulumundan bölgesel çizime 474,817 ms, ilk görüntünün alınmasına 501,459 ms. Tek soğuk örnek. | Süre dosya ve shader hazırlığını, çözmeyi ve test motorunu içeriyor. A50 kare süresi veya GPU ölçümü değildir. Organizatör kesitleri renk ipuçlarıyla bölgelere ayrılır. Belirsiz kesitler korunur. |
| Spektral yüzey sentezi, OpenCV 4.9.0.80 ve NumPy 1.26.4 proje bağımlılıkları | G09 yerel HTTP, R05 22,24 sn, R06 21,66 sn. Güncel R04 isteği 14,12 sn, HTTP 200 ve 1448 × 1086 PNG. | Oda derinliği ve örtülen dokular tahminidir. Yetersiz destek varsa özgün fotoğrafa dönüş sunulur. |
| ARCore ve Filament, A50 | Cihazda bulunan bir fiziksel oturumda ilk yüzey 29,325 sn, dokunma → görünür dekor 1,096 sn, toplam 86,564 sn | Önceki sürümün ölçümü panel hazırlığından sonra başlıyor. Güncellenen başlangıç düzeninin performansı için aynı koşullarda yeni fiziksel oturum gerekli. |

Kaynaklar [G05–G06](../experiments/room-analysis/G05_G06_REPORT.md), [G06–G07](../experiments/room-analysis/G06_G07_REPORT.md), [G09 spektral](../experiments/room-analysis/G09_SPECTRAL_REPORT.md), [Salon önizlemesi](../experiments/room-analysis/G09_CORNER_REPORT.md) ve cihazın `ar_sessions.jsonl` kaydıdır. Farklı fotoğraf, işlem ve donanımlardaki süreler tek bir hız ortalamasına katılmadı. Etiketli karşılaştırma seti olmadığından doğruluk yüzdesi verilmedi.

## G20 — Hata senaryoları

| Senaryo | Beklenen davranış ve yapılan kontrol |
|---|---|
| Servis yok veya adres hatalı | Geçersiz adres widget testinde doğrulandı. Erişim hatası ve zaman aşımı ayrı mesaj verir. Servis keserek fiziksel tekrar yapılmadı. |
| Kamera izni reddi | AR izin reddi durumunu, müşteri fotoğraf seçici kamera izni ve galeri yönlendirmesini gösterir. Kamera izninin fiziksel olarak reddedilmesi bekliyor. |
| Geçersiz fotoğraf | Flutter seçim testi geçti. Yerel boş fotoğraf isteği analizde HTTP 400 ve SAM’de HTTP 422 ile reddedildi. SAM istemcisi boş girdiyi ve okunamayan servis yanıtını Türkçe açıklar. |
| Boş katalog | Firma Kataloğu mevcut boş filtre mesajını gösterir. A50’de boş etkinlik filtresiyle kontrol edilebilir. |
| Geçersiz ölçü veya bütçe | Pozitif cm ve geçerli TL giriş kuralları incelendi. Alternatif uygulama ve yeniden kayıt testi geçti. Hatalı girişler için fiziksel kontrol bekliyor. |
| Yetersiz stok | Adet sınırında artış kapatılır ve neden gösterilir. Ürün eşleşirse tarihî tasarım anlık katalog stokuyla karşılaştırılır. Kayıtlı adet kendiliğinden değiştirilmez. |
| Bağlantı kesintisi | İstek zaman aşımı veya ağ hatasıyla sonlanır. SAM, aracıdan bozuk yanıt gelirse anlaşılır mesaj gösterir. Yeni fotoğrafla işlem sırasında bağlantı kesme fiziksel kontrolü bekliyor. |
| Kayıtlı tasarımı yeniden açma | Kayıt ve yeniden açma, yazma hatası ve bozuk kayıt testleri geçti. Okunamayan liste tekrar deneme sunar. |

## G21 — A50 kabul adımları

- **Müşteri** → **Mekânını Ekle** → galeriden daha önce kullanılmamış fotoğraf seç → **Mekânı Analiz Et** → maske ve kutuları kontrol et → **Bu Mekânla Tasarla** → ürün ekle ve **Kaydet** → **Tasarımlarım** üzerinden yeniden aç.
- **Organizatör** → **Katalog** → **Fotoğraftan Ürün Ekle** → yeni fotoğraf seç → **Parçaları Bul** → kesiti onayla → **Kataloğa Ekle** → etkinlik filtresinde ürünü ve stok bilgisini doğrula.
- Kamera iznini reddetme, analiz sırasında bağlantıyı kesme, geçersiz ölçü/bütçe girme ve stok sınırına ulaşma adımlarında ekranın anlaşılır mesaj verdiğini ve yeniden denenebildiğini kontrol et. USB reverse kullanılırken Wi-Fi’yi kapatmak yerel servisi kesmez.

## G20–G21 — Samsung Galaxy A50 fiziksel kabul kaydı (26–27 Aralık 2026)

G20 ve G21 kullanıcı tarafından onaylandı. R07 ve R08 MediaScanner sonrasında Android dosya seçicide göründü. ADB ile okunan SHA-256 değerleri yerel dosyalarla aynı. Ham fotoğraflar ve ekran kanıtları Git dışında. Yerel kanıt klasörü `experiments/room-analysis/output/a50-g20-g21/`.

| Yerel girdi | Kaynak ve lisans |
|---|---|
| `test-images/R07_Gercek_Salon.jpg` | Adele Berenstein, [Living room area](https://commons.wikimedia.org/wiki/File:Living_room_area.jpg), [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). |
| `test-images/R08_Gercek_Organizasyon.jpg` | SAHAYA RAJAN S, [Stage arrangement](https://commons.wikimedia.org/wiki/File:Stage_arrangement.jpg), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |

### G20 — Hata senaryoları

| Fiziksel adım | Sonuç | Gözlem |
|---|---|---|
| Geçersiz genişlik ve yükseklik | GEÇTİ | Her iki alana 0 yazıldı. Pozitif cm uyarısı göründü. |
| Geçersiz bütçe | GEÇTİ | Negatif girişte geçerli TL bütçesi istendi. |
| Stoktan fazla ürün seçimi | GEÇTİ | R08 sandalyesinde stok 1. Artırma denemelerinde adet 1’de kaldı ve stok sınırı mesajı gösterildi. |
| Analiz sırasında bağlantı kesilip yeniden kuruldu | GEÇTİ | Analiz sürerken ADB reverse kaldırıldı. Bağlantı hatası ve Tekrar Dene gösterildi. Bağlantı geri kuruldu ve aynı R07 analizi tamamlandı. |
| Kamera izni reddi ve yeniden verilmesi | GEÇTİ | Android izin penceresinden reddedildi, Türkçe uyarı göründü. ADB ile izin tekrar verildi ve canlı AR kamerası açıldı. |
| Kayıtlı tasarım yeniden açıldı | GEÇTİ | Uygulama yeniden başladıktan sonra `G21-R07-Kabul` açıldı. Bordo lambader ve taht editörde korundu. |

### G21 — Uçtan uca test

| Fiziksel adım | Sonuç | Gözlem |
|---|---|---|
| R07, gerçek SegFormer ve YOLO analizi | GEÇTİ | A50’de duvar, zemin ve dört nesne döndü. Servis çıktısı R07 dosya özetiyle eşleşti. |
| Duvar, zemin ve nesnelerin doğruluğu | GEÇTİ | Ana yüzeyler ve TV, sandalye, koltuk, sehpa doğru konumda. Lambader otomatik bulunmadı. Perde maskesi güvenilir sonuç vermedi. |
| SAM ile eksik nesne, ad ve kategori | GEÇTİ | Lambader elle seçildi, kesit üretildi, Lambader adı ve Diğer kategorisiyle listeye eklendi. |
| Kesitin editöre aktarımı | GEÇTİ | Lambader oda fotoğrafındaki konumunda ve Diğer kataloğunda göründü. |
| Bölgesel renk dönüşümü | GEÇTİ | Lambader bordo oldu. Çevredeki oda piksellerinde görünür renk değişimi yoktu. |
| Eşya kaldırma ve boş mekân | BAŞARISIZ | R07’de zeminde yeterli kesintisiz doku bulunmadı. Geçersiz önizleme açılmadı. Orijinal Fotoğrafla Devam Et üzerinden editör açıldı. |
| Katalogdan dekor yerleştirme ve örtüşme | GEÇTİ | Kına tahtı sahneye eklendi. Fotoğraftaki koltukla örtüşme uyarısı görüldü. |
| Kaydetme ve yeniden açma | GEÇTİ | `G21-R07-Kabul` kaydı, lambader rengi ve taht kompozisyonuyla tekrar açıldı. |
| Canlı AR sahnesinde görüntüleme | GEÇTİ | Fiziksel hareket sonrası geçerli zemine dokunuldu. Dekor yerleşti ve mavi rehber kayboldu. |
| Rengin AR kompozisyonuna aktarılması | GEÇTİ | İlk denemede bordo lambader özgün rengine dönüyordu. Düzeltmeden sonra aynı kayıtla Evimde Gör 2D önizlemesinde bordo PNG doğrulandı. |
| Düzeltme sonrası canlı AR’de renk | GEÇTİ | Kullanıcı sonraki fiziksel denemede AR renk testini onayladı. |
| R08, organizatör SAM kesiti | GEÇTİ | A50’de beş sandalye ve bir sehpa adayı geldi. İlk sandalye kesiti onaylandı. |
| R08 ürün alanları ve kayıt | GEÇTİ | `G21-R08-Sandalye`, Kına / Diğer, 48 × 86 cm, 150 TL, stok 1, krem renk seçeneği. Değerler test amaçlı girildi. |
| R08 ürününü müşteri editöründe kullanma | GEÇTİ | Kına / Diğer’de kayıt görünür ve seçilebilir oldu. Gerçek SAM kesiti sahneye 150 TL ile eklendi. |

AR düzeltmesi, PNG alınırken fotoğraf kesitini taşıyan widget ağacını yerinde tutar. Böylece shader yeniden başlatılıp kaynak rengi dışa aktarma karesine düşmez. Önceki ve sonraki görüntüler yerel klasörde tutulur.

## G22 — A50 release kurulumu

- Flutter statik analizi uygulama ve test kaynaklarında sorun bildirmedi. Üçüncü taraf eklenti kaynakları uygulamanın lint kapsamı dışında, Android derlemesinde doğrulanır.
- İlk tam Flutter koşusunda eski menü ve görünürlük beklentileri hata verdi. Testler güncel sekme ve düğmelere uyarlandı. Son tam koşudaki 47 başarılı teste ek olarak son pano testi kendi tekrarında geçti.
- Release için Android internet izni eklendi. Açık HTTP yalnız `127.0.0.1` adresine izin verir. Android lint açık `includeSubdomains` niteliğini istedi. Düzeltilen yapı release derlemesini tamamladı.
- Kullanıcı uygulaması kaldırılmadan önce özel verileri erişimi kısıtlı yerel arşive alındı ve arşiv bütünlüğü doğrulandı. `com.example.dekora.delivery` ilk kurulum, boş tasarım listesi ve ilk kamera izin istemiyle doğrulandı. Eski uygulama ve kayıtları cihazda duruyor.
- Release müşteri akışında USB servisinden gerçek R07 analizi döndü. Katalog perdesi sahneye eklendi, `G22-Release-Kabul` adıyla kaydedildi ve tekrar açıldı. Evimde Gör kompozisyonu ve izin sonrası canlı kamera açılışı doğrulandı.
- APK 87.773.551 bayt. SHA-256 `026cd4204311f76be6038d606e28722ef835ce9b17304b9b72718bfd6fa9b210`. Yerel teslim konumu `delivery/dekora-a50-release-arm64.apk`. Ekran kanıtları `experiments/room-analysis/output/a50-g22/` altında Git dışında tutulur.
- Release AR testinde izin verildikten sonra canlı kamera açıldı. Kullanıcının telefonu fiziksel olarak çevirmesiyle mavi rehber oluştu. Geçerli yüzeye dokununca perde yerleşti, rehber gizlendi ve Görünümü Kaydet etkinleşti. Üretilen Galeri PNG'si telefondan okunabildi.
- Release organizatör akışında R08 SAM kesitleri geldi. Kına / Diğer kategorisine stok 1, krem seçeneği ve test fiyatı 150 TL ile sandalye kaydedildi. Aynı ürün müşteri editöründe seçilip sahneye eklendi.
- Müşteri analizi, kayıt, organizatör kesiti ve canlı AR için release kaynaklı işlev kaybı gözlenmedi. Karşılaştırma bu fiziksel akışlarla sınırlıdır. Üretim imzalama anahtarı ayrı bir teslim koşuludur. Mevcut APK geliştirme anahtarıyla imzalanmış release derlemesidir.
