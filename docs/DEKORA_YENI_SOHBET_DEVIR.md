# DEKORA — Yeni sohbet ve Codex için ayrıntılı devir
Güncelleme: 24 Kasım 2026. Bu belge görünür konuşmadaki durumu aktarır; yerel Git deposuna doğrudan erişimle doğrulanmış güncel durum değildir. Yeni ajan kodu inceleyerek dal/commit/dosya durumunu teyit etmelidir.

## 1. Kullanıcının değişmez istekleri
- Flutter ile Samsung Galaxy A50’de çalışan organizasyon dekorasyonu uygulaması teslim edilecek. İlk üç haftalık hedef 22 Kasım–12 Aralık olarak planlandı; 13 Aralık tampondu. Kullanıcı kesin teslim saatini ve haftalık müsaitlik süresini henüz bildirmedi. Bugün iki gün geçti; takvim sıkıştı.
- Zorunlu yöntemler: Derin Öğrenme; SegFormer ile anlamsal segmentasyon; YOLO ile nesne tespiti; Bilgisayarlı Görü ile görüntü/koordinat/maskelerin işlenmesi; gerçek kamera üzerinde AR. Bunlardan biri kapsamdan sessizce çıkarılamaz.
- Model isimleri yalnız raporda veya yorumda geçmeyecek: gerçek girdide çalışıp uygulamaya gerçek sonuç sağlamalı. Hazır sonuç/maske/kutu, çevrimdışı deney veya elle çizim gerçek mobil entegrasyon diye sunulmayacak.
- Kodun yöntemi uygulayan yerlerine Türkçe, açıklayıcı yorum satırları eklenecek: yöntem, girdi, çıktı, kullanım amacı ve önemli sınırlılık. Python, Dart ve Kotlin’de uygun sözdizimi kullan.
- Krem/bordo/sınırlı altın tasarım; eski üç referans görseldeki dokuz ana ekran korunur. Yeni mekân analizi ve yardımcı ekranlarla 17 ana ekran hedefi aşağıda.
- Her ekran ayrı görsel olacak. Üç telefonlu kolaj istenmiyor. Görseller tasarım hedefidir, çalışan uygulamanın ekran görüntüsü veya hazır katalog ürünü değildir.
- Her adım üç bölümle anlatılır: (1) Codex’in yapacağı: tek blokta kopyalanabilir talimat; (2) kullanıcı bitince nerede hangi düğmeye basacak; (3) başarı ölçütü. Kullanıcı sonucu doğrulamadan sonraki adıma geçilmez.
- Küçük, tamamlanabilir işler ver. Aynı turda ekranları, AR hatalarını ve AI modelini topluca değiştirme. Uygun test/analiz sonrası A50 kabulü gerekir. Başarı iddialarını somut kanıta bağla.
- Kullanıcıya gerekli olmayan ham betikleri, yüzlerce satır çıktıyı ve SHA tablolarını ana yanıt olarak dökme. Teknik kayıt dosyalarda; kullanıcıya sonuç, yapacağı ve ölçüt.

## 2. Ürün amacı ve iki ayrı fotoğraf akışı
DEKORA, organizatörün dekor ürünlerini kataloğa aktarması; müşterinin etkinlik seçip bu ürünlerle tasarım yapması, renk/ölçü/bütçe değerlendirmesi, kendi mekânında 2D/AR önizlemesi ve talebi firmaya aktarmasıdır.

A. ORGANİZATÖR FOTOĞRAFI: Tamamlanmış süslü sahne yüklenir. Dekor parçaları aday olarak bulunur, görünür kısımları arka plandan ayrılır, insan kontrolünden geçer, ürün bilgileri girilir ve kataloğa alınır. SAM bu iş için denendi. Bu, müşterinin duvarını/zeminini analiz eden SegFormer akışı değildir.
B. MÜŞTERİ MEKÂN FOTOĞRAFI: Kullanıcının kendi salonu yüklenir. SegFormer duvar, zemin ve desteklenen bölgeleri ayırır; YOLO koltuk/sandalye/masa gibi desteklenen eşyaları kutu/sınıf olarak bulur. Bilgisayarlı görü bu çıktıları aynı fotoğraf koordinat sisteminde birleştirir. Tasarım önizlemesi ve yerleşim uyarıları gerçek analizden beslenir.
C. AR: Seçili dekor kompozisyonu canlı kamerada gerçek yüzeye bağlı gösterilir. Tek fotoğrafın 2D maskesi ARCore’un 3D düzlemi/anchor’ı değildir; doğrudan eşitleme yapılmaz.

## 3. Ortam ve yerel proje
- Kullanıcının Mac’i: Apple Silicon arm64 MacBook Air; önceki terminalde macOS 26.5.
- Yerel depo: dekora proje kökü
- Kullanıcı Mac’te Codex masaüstü uygulamasını ve VSCode’u kullanıyor. Buradaki sohbet Mac dosyalarını kendiliğinden okuyamaz. Yerel yol bu ortamda açılmış sanılmamalı.
- Flutter 3.47.7, Dart 3.13.5 (kullanıcının önceki çıktısı).
- Flutter: /opt/homebrew/share/flutter. Android SDK: $HOME/Library/Android/sdk.
- Flutter JDK ayarı: /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home. AR paketinin JDK17 toolchain ihtiyacı için ayrıca JDK17 kurulduğu raporlandı; JDK21 ayarı korunmuştu.
- Telefon: SM-A505F / Samsung Galaxy A50; cihaz kimliği A50_CIHAZ_KIMLIGI; Android11/API30; android-arm64.
- Başlangıçta disk doluluğu derlemeyi engelledi; kullanıcı temizledi, uygulama çalıştı. Yeni hata olursa geçmişteki disk sorununu otomatik neden sayma.
- Android SDK commandlinetools ve lisanslar tamamlandı. Xcode/CocoaPods sorunları Android teslimini engelleyen iş olarak ele alınmadı.
- AR paketi ar_flutter_plugin_plus 1.1.3; permission_handler12.0.3; vector_math2.4.0; ARCore SDK1.52.0 raporlandı. Kurulu paket ve sürümleri pubspec/lock’tan yeniden doğrula. AGP/Kotlin bakım uyarısı vardı.

## 4. Git geçmişi — hepsi konuşmada raporlanmış, yeni ajan doğrulayacak
- 4f86d7e: ilk katmanlı editör; analiz başarılı, 5 test.
- 1d34f66: etkileşimli editör/geri alma; 12 test. main bu commit’te kalmıştı.
- experiment/arcore-sm-a505f: bağımsız AR deneyi; 175b333. Giriş lib/ar_experiment_main.dart. Test küpü assets/ar/test_cube.gltf, 20cm; gerçek ürün değil.
- feature/evimde-gor-v1: 4aae073 ilk Evimde Gör; 15 test, 34,6MB release APK, A50 kurulumu raporlandı; main’e birleştirilmedi.
- Plan oluşturulurken bildirilen son commit cff3d94; o sırada yalnız docs/teslim-plani.md yeni/kaydedilmemişti. Sonraki pano entegrasyonu yapıldı, fakat commit kimliği burada bilinmiyor. cff3d94’ü güncel HEAD varsayma.
- Mevcut işi silme/hard reset yapma. Önce git status/log/diff ve AGENTS.md oku. Çalışan işleri ayrı commit’lerle koru; main birleştirmesi kullanıcı doğrulamasından sonra ayrı iş.

## 5. Bugün gerçekten bildiğimiz durum
TAMAMLANDI / KULLANICI TELEFONDA DOĞRULADI:
- Temsili oda, perde, LED/yazı ve taht ekleme/kaldırma; sabit katman düzeni; temizle.
- Seçim çerçevesi; sürükleme; sınırlandırma; oranı koruyan görsel ölçek; kaldırma; geri alma. Sürükleme tek geri alma adımı; normalize konumlar.
- Gerçek fotoğraftan SAM ile ayrılan altın pano editöre eklendi. Kullanıcı son mesajında şeffaflık, bağımsız taşıma, büyütme/küçültme, kaldırma ve aynı konum/boyutta geri almanın tamamının çalıştığını bildirdi. Bu ilk başarılı gerçek PNG → A50 editör kabulüdür.
YAPILDIĞI RAPORLANDI, AÇIK SORUN VAR:
- AR kompozisyonu görülebiliyor, fakat son videoda yazı aynalı. Zemin rehberi geç beliriyor; zaman ölçümü yanlış şeyi adlandırıyor. Tam AR kabulü yok.
İSTENDİ, TAMAMLANDIĞI DOĞRULANMADI:
- Tasarımı Kaydet / Kayıtlı Tasarımlar; kapanıp açılınca konum ve ölçeklerin kalması, tekrar kayıtta kopya oluşmaması. Bu son verilen kodlama görevidir. Kullanıcı henüz sonucu göndermedi. Önce mevcut kodu kontrol et; yazılmışsa yeniden yapma.
HENÜZ ENTEGRE DEĞİL / AKSİ İÇİN KANIT YOK:
- SegFormer mekân analizi, YOLO eşya tespiti, mobilden gerçek fotoğraf işleme çağrısı.
- Fotoğraftan katalog kullanıcı arayüzü, kalıcı ürün/varyant modeli, fiyat/adet/stok, renk varyantı, öneriler, özet, firma aktarımı ve tamamlanmış 17 ekran.
- Bir deneyi Python’da çalıştırmak ürünün telefondaki Parçaları Bul düğmesinin çalışması değildir.

## 6. Önceki kaynak dosyalar
Kullanıcı raporlarında: lib/app/dekora_app.dart; lib/editor/decor_item.dart; lib/editor/editor_controller.dart; lib/editor/room_preview.dart; lib/editor/dekora_editor_page.dart; lib/ar_experiment/evimde_gor_page.dart; lib/ar_experiment_main.dart; test/widget_test.dart; docs/ar-teknik-arastirma.md; docs/ar-deney-raporu.md; docs/teslim-plani.md. İsimler yeniden doğrulanmalı; içerikleri bu belgede mevcut sanılmamalı.

## 7. AR hata geçmişi ve kabul
- 4aae073 fiziksel kaydında pano görünür, yazı aynalıydı.
- Sonraki değişikliklerde bir ara “Kompozisyon sabitlendi” denmesine rağmen dekor görünmedi. Başarı mesajı/yükleme sonucu karıştırılmıştı.
- Screen_Recording_20261116-140036_001.mp4 33,6sn: kamera kayıt başında açık; ~14–14,5sn mavi rehber; ~26sn yerleştirme; ~28,5sn görünür dekor, yazı aynalı; mavi rehber ve manuel görünürlük onayı kalıyor.
- 4907ms etiketi kamera isteği→AR takibi; yüzey bulma süresi değil. 139ms, mavi rehber zaten çoktan görünürken dokunuştan sonra hesaplanıyor; ilk rehber süresi diye raporlanamaz.
- PNG’nin kendisi/UV/mesh ön yüzü/negatif ölçek/yerel-dünya dönüşümlerini ayır. “SOL ABC123 → SAĞ” gibi asimetrik test ilk yerleştirmede normal okunmalı; sonra pano kamerayı takip etmemeli.
- Ayrı ölç: oturum isteği, ilk görüntü varsa gerçek olay, TRACKING, ilk uygun plane, rehber görünürlük isteği, geçerli dokunuş, anchor, model yükleme/ekleme. Eklenti olay sunmuyorsa ölçülmedi de; API yanıtını çizilmiş kare sayma.
- Model yüklenemiyorsa sahte başarı/gizlenen rehber yok; yeniden deneme mümkün. Rehber yerleştirmede gizlenmeli, sıfırlamada dönmeli. Oturum/kamera çıkışta serbest kalmalı.
- Fiziksel kabul: üç yeni oturum, normal yazı, aynı mekân noktasında pano, reset/yeniden yerleştirme, editöre dönüşte tasarım korunması, normal Kamera uygulamasının çalışması.
- Mevcut AR 2B şeffaf kompozisyonun dik pano olarak anchor’a bağlanmasıdır; gerçek 3B mobilya, otomatik hassas cm veya otomatik fiziksel çarpışma vaat etme.

## 8. Fotoğraf deneyleri — kaybolmaması gereken sonuçlar
Yerel deney kökü: experiments/photo-extraction
Girdiler raw altında, kayıt inputs.local.md; çıktı output altında. Ham fotoğraflar Git dışındaydı.
F01: 01_koltuklu_sahne.jpg, 6627×4418; Wikimedia Wedding_Stage_Decor_2024.jpg; Shagun Wedding & Events, CC BY-SA4.0. Önceki sohbette “bordo koltuk” denmişti, YANLIŞ: beyaz koltuk. Beklemede.
F02: 02_isikli_kemer.jpg, 4392×3012; Wikimedia Indoor_wedding_stage_decoration_in_Kerala.jpg; Ayga Events CC BY-SA4.0. Ortada pembe koltuk, önünde altın sehpa, sağ üstte avize.
F03: 03_ortusen_dekor.jpg, 3280×1476; Wikimedia Wedding_Stage.jpg; Kasyap CC BY-SA4.0. Önceki “kapalı çiçek halkası ve kırmızı sandalye” tarifi YANLIŞ. Sağda beyaz perdeye komşu altın kabartmalı dik pano gerçek hedef.

F02 PEMBE KOLTUK: imagegen döşeme ayrıntılarını değiştirdiği için reddedildi. Elle çokgen+renk filtresi kaynak pikselleri korudu ama görünür kumaşı fazla sildi. Katalog için reddedildi: kısmen örtülü ve görünür kumaş eksik. Bu model başarısı değil. Sehpanın örttüğü bölgeler tamamlanmayacak; fotoğraftan görünmeyen ürün uydurulmayacak.
F02 AVİZE: SAM ViT-B yönlendirmeli segmentasyon, asistanın kutusu. Model facebook/sam-vit-base, revision70c1a07f894ebb5b307fd9eaaee97b9dfc16068f, raporlanan Apache2.0, PyTorch2.2.2/Transformers4.36.2 CPU. Üç aday maske saklandı, aday1 seçildi. Tahmini skor0,9088 gerçek ölçülmüş IoU değil. İndirme/yükleme61,30sn ve çıkarım/geri izdüşürme35,86sn tek CPU denemesi; telefon hızı değil. V1 ana gövdeyi ayırdı, ince zincirler koptu; katalog onayı yok. V2 iki pozitif/iki negatif noktayla iyileşmedi, duvarı aldı; reddedildi. Tur kapatıldı. İlk çıktılar korunacak.
F03 ALTIN PANO: SAM ile asistanın kutusundan, kaynak RGB değiştirilmeden şeffaf kesit. Elle düzeltme/tamamlama yok. Yol output/03_altin_pano_sam_v1/03_altin_pano_first.png. Sağ dal izi ve sol alt örtülme notu var. Editör deneyi için onaylandı ve A50’de çalışması kullanıcıca doğrulandı. Nihai ticari katalog onayı veya genel model doğruluğu iddiası değil.
- Lisans/kaynak ve türev değişikliği kaydı görselle taşınacak. Ticari firma stoğu/fiyatı bu fotoğraflardan varsayılmayacak.

## 9. Zorunlu yöntemlerin uygulanabilir sözleşmesi
Derin öğrenme ayrı bir altıncı model gerektirmez; SegFormer ve YOLO bunun somut modelleridir.
### SegFormer
Girdi: müşterinin orijinal oda fotoğrafı + yön bilgisi. Çıktı: fotoğraf koordinatlarına geri taşınmış sınıf haritası/duvar-zemin maskeleri, model ve checkpoint kimliği. Seçilen checkpoint’in sınıf haritası gerçekten incelenmeli; etiket indeksi tahmin edilmemeli. Önerilen ilk aday ADE20K eğitilmiş küçük SegFormer-B0; kesin sürüm, ağırlık lisansı ve yerel ölçüm seçilmeden tamamlandı sayılmaz. Kullanıcı arayüzü gerçek maske bindirmesini ve düzeltme imkânını gösterir. Sonuç yerleşimde kullanılmalı, yalnız güzel bir renkli ekran olmamalı.
### YOLO
Girdi: aynı oda fotoğrafı. Çıktı: desteklenen eşya sınıfı, kutu, güven skoru. Hazır COCO modeli her özel kına ürününü tanımaz. Koltuk/sandalye/masa gibi hedef sınıfları yüklü model.names haritasından doğrula; özel perde/LED/yazı algılamayı ayrıca çözmeden vaat etme. Sabit kutu yok. İki farklı fotoğraf kutuları değiştirmeli. Hedef bulunmazsa boş liste normal bir sonuçtur.
### Bilgisayarlı görü
EXIF yönü, yeniden boyutlandırma, kutu ve maske koordinat geri dönüşü, alfa kompozisyonu, maske alanları ve görsel çakışma kontrolü. Oda analizi + seçilmiş duvar bölgesi + eşya kutularından 2D yerleşim önerisi/uyarısı çıkar. Bir kutuyla örtüşmek gerçek dünyada fiziksel çarpışma kanıtı değildir. Görüntüden referans olmadan metre çıkarma; gerçek ölçüleri kullanıcı/firma girer.
### AR
Canlı kamera, ARCore çalışma zamanı/izin, plane hit-test, anchor, mevcut kompozisyonun yönü, reset/çıkış/kayıt. SegFormer duvar maskesiyle AR plane’ini aynı veri sanma.
### SAM
Organizatör fotoğrafından kaynak pikseli koruyan yönlendirmeli ürün ayırma yardımcısıdır. SegFormer veya YOLO’nun yerine geçmez; kullanıcı bu iki modeli kesin istiyor. Tespit+maskeleme ayrı raporlanır.

## 10. Yorum satırı standardı
Python örnekleri (gerçek fonksiyona yerleştirilecek, henüz uygulanmış kod değil):
# YÖNTEM: DERİN ÖĞRENME / SEGFORMER — Oda fotoğrafından duvar ve zemin sınıf maskelerini üretir.
# Model etiketlerini checkpoint yapılandırmasından okur; maskeyi orijinal fotoğraf boyutuna geri taşır.
# YÖNTEM: NESNE TESPİTİ / YOLO — Desteklenen mevcut eşyaları sınıf, güven skoru ve kutuyla döndürür.
# YÖNTEM: BİLGİSAYARLI GÖRÜ — Fotoğraf, kutu ve maskeleri aynı koordinat sisteminde birleştirir; cm ölçmez.
Dart örnekleri:
// YÖNTEM: DERİN ÖĞRENME ENTEGRASYONU — Analiz servisini çağırır; model bu Dart fonksiyonunda çalışmaz.
// YÖNTEM: ARTIRILMIŞ GERÇEKLİK — Kompozisyonu hit-test sonucu oluşan anchor’a bağlar.
Her giriş noktasını yorumla, her satırı süsleme. Gerçek model çağrısına model adı/revision, giriş normalizasyonu, etiket eşlemesi, çıktı dönüşümü; hata durumuna gerçek anlamını yaz. İşin done ölçütü yorum değil çalıştırma kanıtıdır.

## 11. Mimari kararı — öneri ve teyit gerektiren ayrım
Kesin: mobil Flutter/Dart; deneylerde Python; Android köprüsü varsa Kotlin. A50’de iki büyük modeli doğrudan çalıştırma henüz ölçülmedi.
Hızlı başlangıç önerisi: Python analiz servisi, modeller bir kere yüklenir; Flutter gerçek fotoğrafı gönderir, maskeler/kutular döner. Geliştirmede Mac’te çalışabilir ama teslim için erişim/başlatma/bağlantı kesintisi senaryosu çözülmeden ürün hazır sayılmaz. Fiziksel telefonun localhost’u Mac değildir; ağ erişimi uçtan uca denenmeli. Kullanıcı odasının fotoğrafı başka servise gönderilecekse akışta anlaşılır bilgi olmalı. Gizli API anahtarı APK içine konmamalı.
Katalog/talep taşınması ayrı bir karardır: öneri yerel kalıcı kayıt + sürümlü paket dışa/içe aktarımıdır; kullanıcının bunu Codex’e gönderip onayladığına dair açık teyit görünmüyor. Başlangıç önerisini onaylanmış backend kararı gibi sunma. Analiz servisi kurmak otomatik katalog senkronizasyonu sağlamaz. Hesap, anlık stok ve otomatik alındı bildirimi ayrıca iş gerektirir.
Yeni ajan en fazla üç önemli kararı kısa sorabilir; erişilebilir depo bilgisini kullanıcıya yeniden sormaz. Aynı anda tüm altyapıyı yeniden yazmaz.

## 12. Veri modeli ve hesap kuralları
Company→Product→ProductVariant; SourcePhoto→ExtractionCandidate; yalnız onaylı aday Product’a dönüşür. Design→DesignItem; Request değişmez DesignSnapshot içerir. Yeni: RoomPhoto ve RoomAnalysis (fotoğraf kimliği/hash, orijinal boyut/yön, model/revision, maskeler, kutular, zaman, hata, kullanıcı düzeltmesi). Design aynı RoomAnalysis ve fotoğraf kimliğine bağlanır; eski analiz başka fotoğraf üstüne binmez.
Product: id, firma, ad, kategori, etkinlikler, kaynak, şeffaf görsel, küçük resim, yayın/onay durumu.
Variant: renk, gerçek width/height/depthCm, birim kiralama bedeli kuruş, para birimi, adet/set birimi, stok, kullanılabilirlik.
DesignItem: instanceId, variantId, konum, görsel ölçek, sıra, adet/renk isteği/onay. İki ayrı görsel örneğiyle fiyat adedini iki kez sayma.
Gerçek cm ve normalize ekran konumu ayrı. Ölçü bilinmiyorsa null ve kontrol edilemedi; 0 veya uydurma değer değil. Satır=adet×birim fiyat. Referans örnek:3500+2×3000+1500+7500=18500TL. Kurulum/taşıma ayrıca. Fotoğraftan fiyat tahmin etme.
Renk gerçek stok varyantı veya firma onayı gereken görsel istektir. Sadece seçili ürün değişir; apply/cancel ve undo tutarlı. Yerleşim hesabında üst üste konan dekor genişliklerini körlemesine toplama; fiziksel konum/boyut modelini açık tanımla.
Paket: sürüm, kimlikler, manifest, görseller, kaynak/lisans; tekrar içe alım çoğaltmamalı. Bozuk dosya/eksik görsel/uyumsuz sürüm yönetilir. Paylaşım iptali teslim edildi sayılmaz. Talep stok rezervasyonu değildir.
Kalıcı kayıt: cache yerine uygulama belge alanı, atomik kayıt/önceki kaydı koruma; eksik ürün kayıt açılışını çökertmemeli. Kaydı güncelleme ile yeni tasarım ayrı.

## 13. Tasarım ve ekran sözleşmesi
Krem #FBF7EF, bordo #711B2E, altın #C49A46, koyu okunaklı metin; serif başlık/sans gövde; Türkçe. A50 küçük ekranında kaydırma, klavye, SafeArea; 48dp civarı dokunma hedefleri; yalnız renkle durum anlatma. Ekran görselleri Flutter bileşeni olarak uygulanır, tek bir ekran fotoğrafı uygulamanın kendisi değildir. Oda arka planı ve dekor ürünleri ayrı katmanlar.
Müşteri alt menüsü Keşfet/Tasarımlarım/Profil. Firma Katalog/Talepler/Profil. Ekstra zil/sepet/5’li menü maket üretiminde görünürse gereksinim değildir. AR maketindeki “gerçek boyutta” cümlesi YANLIŞTIR: kodda “Dekoru kendi alanında görüntüle” ve temsili ölçek notu kullan. Ürün/fiyat örnekleri gerçek kayıt verisinden gelir. Aynı design ekranlar arasında aynı görünmeli; maketlerdeki farklı sahneler farklı tasarımların örneğidir.

## 14. Her ekranın ayrı görev açıklaması ve kabul testi

### 01 — Rol seçimi
**Görsel/yerleşim:** DEKORA başlığı, ince altın dekor ikonu, 'Etkinliğini birlikte tasarlayalım' açıklaması. İki büyük şık kart 'Müşteri olarak devam et' koltuk ikonu ve 'Organizatör olarak devam et' katalog ikonu. Alt açıklama 'Bu cihazda rolünü değiştirebilirsin.' Hesap giriş formu yok.
**İşleyen modül:** Rol/gezinti.
**Kullanıcının testi ve başarı ölçütü:** İki rol doğru başlangıca gider; rol değiştirmek kayıtları silmez ve başka firmanın kaydına erişim gibi sunulmaz.

### 02 — Etkinliğini Seç
**Görsel/yerleşim:** İki sütun altı gerçekçi fotoğraf kartı: Kına bordo taht, Söz / Nişan krem çiçek kemeri, Düğün beyaz çiçekler, Bride pastel balonlar, Doğum Günü pasta dekoru, Cinsiyet Partisi pembe mavi balonlar. Alt menü Keşfet, Tasarımlarım, Profil.
**İşleyen modül:** Etkinlik filtresi.
**Kullanıcının testi ve başarı ölçütü:** Altı kartın her biri doğru filtreyle açılır; boş katalog açıkça gösterilir.

### 03 — Mekânını Ekle
**Görsel/yerleşim:** Gerçek sade salon fotoğrafı geniş kartta: beyaz duvar, ahşap zemin, bej kanepe solda, küçük masa sağda. Açıklama 'Dekoru yerleştireceğin alanı seç.' İki seçenek Galeriden Seç ve Fotoğraf Çek. Alan genişliği ve yüksekliği için 300 cm ve 240 cm alanları; not 'Ölçüleri kendin gir. Fotoğraftan kesin ölçü hesaplanmaz.' Bordo 'Mekânı Analiz Et' düğmesi.
**İşleyen modül:** Derin öğrenme çağrısının girdisi.
**Kullanıcının testi ve başarı ölçütü:** İki farklı oda fotoğrafı seçilir; iptal/izin reddi yönetilir; geçersiz ölçü kabul edilmez; analiz eski fotoğrafı kullanmaz.

### 04 — Mekân Analizi
**Görsel/yerleşim:** Aynı salon fotoğrafı üzerinde şeffaf bordo duvar maskesi, altın zemin maskesi, kanepe üzerinde ince kutu Koltuk, masa üzerinde kutu Masa. Üstte Duvar / Zemin / Eşyalar anahtarları. Alt kart 'Analizi kontrol et' 'Duvar ve zemin ayrıldı. 2 eşya bulundu.' 'Sonucu Düzelt' ikincil, 'Bu Mekânla Tasarla' ana düğme. UI üzerinde model teknik adları yok.
**İşleyen modül:** SegFormer + YOLO + bilgisayarlı görü.
**Kullanıcının testi ve başarı ölçütü:** Gerçek maskeler ve kutular açılıp kapanır; farklı fotoğraf sonucu değişir; düşük kaliteli veya boş sonuç hata/başarıyla karıştırılmaz; düzeltme kaydedilir.

### 05 — Organizasyonunu Tasarla
**Görsel/yerleşim:** Üst tahmini toplam 18.500 TL. Büyük oda önizlemesi: siyah tül perde, altın yaprak LED iki yanda, beyaz altın taht ortada, düz okunan Henna Night yazı. Seçili perdenin ince bordo çerçevesi. Önizleme üzerinde küçük Evimde Gör düğmesi. Alt kategori şeridi Fon Perde Çiçek Balon LED Taht. Dört perde küçük resmi ve 2800/2400/2600/3200 TL. Renk Boyut Sil araçları; Geri Al ve Kaydet ikonları.
**İşleyen modül:** Bilgisayarlı görü kompozisyonu + analiz sonuçları.
**Kullanıcının testi ve başarı ölçütü:** Pano A50’de çalışıyor: bu regresyon korunur. Fotoğraf arka planı, seçili ürün ve fiyat aynı state’ten gelir; undo ve sınırlandırma çalışır.

### 06 — Rengini Değiştir
**Görsel/yerleşim:** Oda dekorunda yalnız perde bordo, LED altın taht krem. Alt ürün paneli Çapraz Tül, 'Seçili ürünün rengini değiştir.' Siyah Bordo Krem Pembe yuvarlak renk seçenekleri, Bordo seçili. Not 'Bu renk için firma onayı gerekli.' Rengi Uygula ana ve Vazgeç ikincil düğme.
**İşleyen modül:** Seçili ürün maskesi/varyantı.
**Kullanıcının testi ve başarı ölçütü:** Yalnız perde değişir; vazgeç eski rengi korur; uygulandıktan sonra undo ve kayıt/açma aynı rengi verir.

### 07 — Akıllı Öneriler
**Görsel/yerleşim:** Dekor önizleme küçük; Alan 3,0 × 2,4 m Bütçe 20.000 TL iki alan. Uyarı 'Dekor genişliği 3,6 m — alanı aşıyor.' Daha dar yerleşim öneri kartı: 'Yan ürünleri azaltarak 2,8 m genişliğe uyarlayın.' Öneriyi Uygula butonu. 'Öneri, kayıtlı ölçü ve fiyatlara göre hazırlanır.' İlhama Göz At bağlantısı.
**İşleyen modül:** Ölçü/fiyat kuralları + 2D analiz.
**Kullanıcının testi ve başarı ölçütü:** Ölçüsü bilinmeyene kontrol edilemedi; bütçe hesabı gerçek; öneri tasarımı gerçekten değiştirir ve geri alınır.

### 08 — Evimde Gör
**Görsel/yerleşim:** Gerçek sade salonda kamera AR önizlemesi. Siyah perde altın LED krem taht ve düz okunan Henna Night yazısı tek dik pano kompozisyonu olarak zeminde. 2D / AR anahtarı AR seçili. Başarılı yerleştirme durumunda mavi plane yok. Üst 'Dekor yerleştirildi'. Sıfırla ve eksi artı, alt Görünümü Kaydet ve Ölçüleri Kontrol Et. Küçük dürüst not 'AR görünümü temsili; ölçüleri ayrıca doğrulayın.'
**İşleyen modül:** ARCore/anchor.
**Kullanıcının testi ve başarı ölçütü:** Üç yeni oturumda normal yazı, sabit anchor, reset, çıkış ve kamera serbest bırakma; ölçü iddiası yok; görünüm gerçekten kaydolur.

### 09 — Tasarım Özeti
**Görsel/yerleşim:** Dekor önizleme, Etkinlik Kına, dört satır: Fon perde 1×3500, Yaprak LED 2×3000, Yazı 1×1500, Kına tahtı 1×7500. Tahmini toplam 18.500 TL. Kurulum taşıma ayrıca ve renk firma onayı gerekli notları. Talep Paketini Paylaş ana, Tasarımı Düzenle ikincil düğme. Alt menü Keşfet Tasarımlarım Profil.
**İşleyen modül:** Fiyat/snapshot/paket.
**Kullanıcının testi ve başarı ölçütü:** Adet×birim toplamı eşleşir; geri dönüş düzeni korur; iptal edilen paylaşım teslim sayılmaz.

### 10 — Tasarımlarım
**Görsel/yerleşim:** İki kayıt kartı gerçekçi dekor küçük resimleri: 'Bordo Kına Tasarımım' 'Krem Nişan Tasarımım'. Tarih, 18.500 TL ve 12.000 TL. Düzenle ikonu ve üç nokta. Üst Yeni Tasarım bordo buton, arama alanı. Alt menü Keşfet Tasarımlarım seçili Profil. Kaydetme ve yeniden açma amacı okunaklı.
**İşleyen modül:** Kalıcı kayıt.
**Kullanıcının testi ve başarı ölçütü:** Kapat/aç sonrası aynı ürün/konum/ölçek/renk; tekrar kaydet aynı kaydı günceller, kopyalamaz.

### 11 — Talepler
**Görsel/yerleşim:** Organizatör tarafı. Üst Talep Paketi İçe Aktar bordo düğme. Kart: Talep #D-001, Kına Tasarımı, 18.500 TL, 'İçe aktarıldı' durum rozeti. İkinci kart #D-002 'İnceleniyor'. Küçük özet ürün sayısı ve renk onayı. 'Paket içe aktarmak stok rezervasyonu oluşturmaz.' Alt Katalog Talepler seçili Profil.
**İşleyen modül:** Paket içe aktarımı.
**Kullanıcının testi ve başarı ölçütü:** Geçerli paket başka cihazda okunur; aynı paket tekrarı çoğaltmaz; içe aktarılan talep orijinal snapshot’ını korur.

### 12 — Profil
**Görsel/yerleşim:** Rol Müşteri / Organizatör anahtarı, Organizatör seçili. Firma adı 'Örnek Organizasyon', iletişim telefonu örnek alanı, İletişim bilgilerini düzenle. Rol değiştir, Kaynaklar ve Lisanslar, Yardım ve Kullanım. Not 'Yerel profil; çevrimiçi hesap değildir.' Alt Katalog Talepler Profil seçili. Kişisel gerçek veri yok.
**İşleyen modül:** Yerel rol/iletişim.
**Kullanıcının testi ve başarı ölçütü:** Rol/iletişim kalıcı; rol geçişi veri karıştırmaz; lisans ve yardım içerikleri açılır.

### 13 — Organizasyon Fotoğrafı
**Görsel/yerleşim:** Organizatör ekranı. Büyük fotoğraf: siyah perde, altın yaprak LED, krem taht, çiçekler dekor sahnesi. Etkinlik Kına açılır alanı. Ana Parçaları Bul ve ikincil Fotoğrafı Değiştir. Not 'Sonuçları kataloğa eklemeden önce kontrol et.' Alt Katalog Talepler Profil.
**İşleyen modül:** Organizatör fotoğraf girdisi.
**Kullanıcının testi ve başarı ölçütü:** Yeni sahne fotoğrafı gerçek analiz girdisi olur; fotoğraf değişince önceki adaylar geçersizleşir.

### 14 — Bulunan Parçalar
**Görsel/yerleşim:** Aynı sahne üzerinde 1 perde 2 LED 3 taht 4 çiçek renkli numaralı kutular. Altta dört satır küçük resim, ürün adı, kategori seçimi, düzenle, onay kutusu. 'Parça Ekle' ikincil eylem. 'Eksik veya örtülü bölgeleri kontrol et.' Uyarısı. Ana Seçilenleri Onayla. Model çıktısı teknik örnek görseldir, ekranda sahte metrik yok.
**İşleyen modül:** Tespit + SAM yardımcısı; kapsam doğrulanmalı.
**Kullanıcının testi ve başarı ölçütü:** Kutuyla satır eşleşir; yanlış kategori düzeltilebilir; elle seçilen aday otomatik bulundu diye yazılmaz; yalnız onaylı parçalar geçer.

### 15 — Ürün Bilgileri
**Görsel/yerleşim:** Büyük izole altın yaprak LED çifti temiz krem fonda. Ad 'Yaprak LED', Kategori LED Işık. Genişlik 80 cm Yükseklik 180 cm. Birim kiralama 3.000 TL / adet. Stok adedi 2. Altın Gümüş renk varyantları. Kullanılabilir anahtarı. Ana Kataloğa Ekle. Arka planı düzelt ikincil bağlantı.
**İşleyen modül:** Kalıcı ürün/varyant.
**Kullanıcının testi ve başarı ölçütü:** Ad/fiyat/ölçü/stok doğrulanır; şeffaf görsel kalıcıdır; yeniden açılışta ürün durur ve müşteri kataloğuna ulaşır.

### 16 — Firma Kataloğu
**Görsel/yerleşim:** Organizatör. Üst Fotoğraftan Ürün Ekle büyük bordo düğme. Katalog Paketini Paylaş ikincil. Kına Söz/Nişan Düğün yatay filtreler. İki sütun 4 ürün: Fon perde 3500 TL, Yaprak LED 3000 TL/adet stok2, Kına tahtı 7500 TL, Çiçek 1200 TL. Küçük renk ve kullanılabilir rozetleri, ürün düzenle ikonu. Alt Katalog seçili Talepler Profil.
**İşleyen modül:** Katalog yönetimi/paket.
**Kullanıcının testi ve başarı ölçütü:** Filtre/düzenleme/kullanılabilirlik çalışır; bozuk paket anlaşılır reddedilir; stok rezervasyonu vaadi yok.

### 17 — İlhamlar
**Görsel/yerleşim:** Kına Nişan Düğün filtreleri, iki büyük dekor fotoğraf kartı bordo ve krem; başlık 'Bordo ve Altın' ve 'Krem Çiçekler'. Her kart altında 'Kaynak: örnek lisanslı içerik' notu, favori kalbi. Bu Tarzda Tasarla bağlantısı. 'Görseldeki tüm ürünler katalogda bulunmayabilir.' dürüst küçük açıklama. Alt Keşfet Tasarımlarım Profil.
**İşleyen modül:** İzinli ilham kayıtları.
**Kullanıcının testi ve başarı ölçütü:** Kaynak/izin açık; favori kalıcı; tarzı uygula yalnız mevcut ürünlerle eşleşen düzen kurar, fotoğrafı ürün diye eklemez.

## 15. Ana ekranların içindeki paneller ve durumlar
17 görsel normal ana ekranlardır. Yeni sayfa sayısını şişirmeden şu durumlar ayrıca kodlanacak: ürün seçimi/maske düzeltme paneli; boyut/konum/adet araçları; tasarım adlandırma; kayıt silme onayı; talep ayrıntısı; alan/bütçe girişi; katalog paketi içe alımı; lisans/yardım; fotoğraf seçim izni; analiz sürüyor/boş/hata/iptal; AR taranıyor/izin reddi/desteksiz/yükleme hatası. Hiçbir düğme boş onPressed ile final sayılmaz. Paket içe alma müşteri etkinlik/katalog akışından erişilebilir olmalı.

## 16. Üretilen maketlerde kodlamadan önce düzeltilecekler
Bunlar işlev kanıtı değil ayrı tasarım örnekleridir. Yazılı sözleşme çelişkide üstündür.
- Mekân Analizi maketindeki fotoğrafın yükleme ekranından farklı/dekorlu olması örnektir; gerçek uygulamada AYNI kullanıcının fotoğrafı ve aynı analysisId korunur. Üstüne çizilen renkler gerçek maskeden gelmelidir.
- Mekân Analizi/Akıllı Öneriler görsellerindeki 5’li menü ve sepet/zil gereksinim dışı. Üçlü rol menüsü uygulanır.
- AR’de “gerçek boyutta” cümlesi kaldırılır. Kompozisyon fotoğrafları farklı görünse de gerçek uygulamada editörün birebir ürünü/renk/yerleşimi korunur. Katalog ürünlerini yeniden imagegen ile çizip AR’ye koyma.
- Organizasyon Fotoğrafı görselinde “Ana Parçaları Bul” / “İkincil Fotoğrafı Değiştir” yerine tam etiketler “Parçaları Bul” / “Fotoğrafı Değiştir”.
- Bulunan Parçalar görselinde 3 numaralı kutu arka fon üzerinde ama “Taht” yazıyor: gerçek kutu tahta gitmeli; satır kategori Taht olmalı. Onay düğmesi “Seçilenleri Onayla”. Alt menü firma menüsüdür.
- Ürün Bilgileri “Ana Kataloğa Ekle” yerine “Kataloğa Ekle”. İki LED’li görsel bir SET ise birim set olarak açık olmalı; adet fiyatını iki ürünle karıştırma. Form gerçek düzenlenebilir alanlar olmalı.
- Firma Kataloğu “Üst Fotoğraftan Ürün Ekle” değil “Fotoğraftan Ürün Ekle”.
- Öneriler görselindeki “(iki alan)” gereksiz. 3,6/2,8m değerleri gerçek hesap ve gerçek düzen değişikliğine dayanır.
- Görsellerdeki örnek tarih, adet, fiyat, ürün/firma isimleri sabit iş mantığına dönüşmez.

## 17. Güncellenmiş kalan süre planı — kapasite bilinmeden kesin bitiş sözü değil
24 Kasım: depo ve kalıcı kayıt görevini kontrol et; tamamlanmışsa kullanıcı kabulüyle kapat. Beş zorunlu yöntemi plan/checklist'e işle. Yerel gerçek SegFormer/YOLO oda denemesini başlat; duvar/zemin ve eşya içeren birkaç yeni oda fotoğrafı gerekecek, eski düğün sahneleri bunu karşılamaz.
25–26 Kasım: checkpoint/etiket/model yükleme; en az iki farklı oda fotoğrafında gerçek maske+kutular; servis/cihaz çalışma yerini ölçümle seç; Flutter fotoğraf→analiz→aynı fotoğrafta overlay ilk dikey akışı.
27–28 Kasım: analiz sonucunun gerçek editör yerleşimine etkisi; maskeler/nesne kutuları için kullanıcı düzeltmesi; organizatörün onaylı cutout+ürün bilgisi→kalıcı katalog en küçük akışı. KAPI1 yeni oda analizi nedeniyle yeniden ölçülür; geçmiş tarih gerçekleşmiş sayılmaz.
29 Kasım–1 Aralık: 17 ekranın ortak tema ve dolaşımı, altı etkinlik filtresi, dinamik katalog, renk ve kayıt. Fotoğraf işleme yalnız Mac betiğinde kalamaz; APK’dan uçtan uca çağrı gösterilir.
2–3 Aralık: bütçe/alan/2D engel kuralları; özet; kararlaştırılan paket aktarımı; iki cihaz testi.
4–5 Aralık: AR yön hatası ve gerçek ölçüm; rehber/reset/kamera yaşam döngüsü; aynı tasarımın özet/AR/kayıt bütünlüğü. KAPI2 tam akış ve beş yöntem için kanıt.
6–8 Aralık: referans ekran farkları ve gerçek hatalar, izin/bağlantı/bozuk paket/eksik ürün/düşük kaliteli fotoğraf. Özellikleri sabitle.
9–10 Aralık: temiz kurulumda üç farklı tam senaryo; daha önce geliştirmede kullanılmayan oda/sahne fotoğrafları; performans kaydı.
11–12 Aralık: son APK/commit/hash, rapor, demo video, model kaynakları ve sınırlılıklar. Kesin teslim kullanıcının bildirdiği tarihe göre güncellenir.
Takvim saparsa yöntemlerden birini gizlice çıkarma veya sabit örnekle gizleme; kanıta göre iş sırasını/kapsamı kullanıcıyla netleştir. Zorunlu yöntemleri önce gerçek girdilerle çalıştırmak, tüm ekranları önce boyamaktan önceliklidir.

## 18. Kabul kanıtları ve akademik rapor
- Derin öğrenme: kullanılan gerçek modeller/checkpoint’ler; hazır model kullanıldıysa sıfırdan eğitildi deme.
- SegFormer: farklı odalarda girdi+maskeler, sınıf haritası, kullanıcı düzeltmesi, seçilen duvarın öneriye etkisi. Referans maske varsa IoU; yoksa yüzde doğruluk uydurma.
- YOLO: gerçek kutular/sınıflar, başarısız/boş sonuçlar, desteklenen sınıflar. Referans kutu yoksa mAP iddia etme.
- Bilgisayarlı görü: kaynak/ekran koordinat dönüşümü testi ve 2D engel uyarısına somut örnek; gerçek cm/çarpışma sınırlılığı.
- AR: A50 kısa video ve üç oturumda ayrı süreler; APK yüklemesi anchor kararlılığı kanıtı değildir.
- SAM: önceki koltuk/avize başarısızlıkları ve pano başarısı gizlenmez. Üç örnek genel model doğruluğunu kanıtlamaz.
- Kayıt: işlem sonrası uygulamayı kapat/aç; aynı kimlik güncellemesi. Paket: hedef cihaz açma/import.
- flutter analyze, anlamlı birim/widget/entegrasyon testleri; otomatik test ile fiziksel kabul ayrı satırlar.
- Rapor modeli gerçekte nerede çalıştırdığını (Mac CPU/servis/mobil), ilk model yükleme ile sıcak çıkarım sürelerini ve ağ süresini ayırır. CPU deneyi A50 performansı diye yazılmaz.

## 19. Yeni sohbette ilk yanıt ve ilk iş
İlk yanıt “projeyi sıfırdan kuralım” olmayacak. Bu belgeyi okuyup doğrulanmış durum, bekleyen kalıcı kayıt görevi, yeni zorunlu mekân analizi, açık AR hataları şeklinde kısa özet ver. Mac’e erişmeyen yeni ChatGPT sohbeti güncel kodu okumuş gibi davranmaz; kullanıcıya Codex’e yapıştıracağı dar görevi verir.
Mac Codex ilk işi: AGENTS/Git/pubspec/plan ve kayıt kodu read-only incelemesi; kullanıcıdan teyit bekleyen kayıt testini netleştirme. Ardından gerçek SegFormer+YOLO için aynı fotoğraf kimliğine bağlı giriş/çıkış sözleşmesi ve en küçük test. Yeni sohbetin ilk turunda tüm 17 ekranı ve modelleri yeniden yazma.
Her yanıtta:
1) Codex’in yapacağı — tek kopyalanabilir blok.
2) Kullanıcının yapacağı — somut ekran/düğme ve beklenen sonuç.
3) Başarı ölçütü — geçti/kaldı denebilen gözlem.
Kullanıcının “çalıştı” bildirimi yalnız denediği özelliği kapatır; örneğin pano editör kabulü tüm AR’yi veya otomatik parça tespitini kapatmaz.

## 20. Resmî teknik başlangıç kaynakları
- SegFormer: https://huggingface.co/docs/transformers/en/model_doc/segformer
- Semantik segmentasyon: https://huggingface.co/docs/transformers/tasks/semantic_segmentation
- YOLO detection: https://docs.ultralytics.com/tasks/detect/
- COCO sınıfları: https://docs.ultralytics.com/datasets/detect/coco/
- SAM: https://github.com/facebookresearch/segment-anything
- ARCore: https://developers.google.com/ar/develop/fundamentals
- Anchor: https://developers.google.com/ar/develop/anchors
Model ve ağırlıkların gerçek lisansları/sürümleri kurulumda ayrıca doğrulanır. Bu kaynaklar seçilmiş checkpoint’in başarı testi yerine geçmez.

