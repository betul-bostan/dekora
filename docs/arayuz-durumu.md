# DEKORA arayüz referans durumu

Güncelleme: 4 Aralık 2026

Bu dosya `docs/arayuzler` altındaki tasarım hedeflerini çalışan Flutter
ekranlarıyla eşlemek için tutulur. Referans görselin mevcut olması ekranın kodda
uygulandığı veya Samsung A50'de doğrulandığı anlamına gelmez. Fiziksel kabul,
uygulamadaki ekranın A50 ekran görüntüsü referansla yerleşim, renk, düğmeler ve
işlev bakımından karşılaştırıldığında ayrıca kaydedilecektir.

| No | Ekran adı | Gerçek görsel dosyası | Flutter eşlemesi | Referanstan kalan fark |
|---:|---|---|---|---|
| 01 | Rol seçimi | `01_rol_secimi.png` | `DeliveryHome._rolePage` | İki rol çalışır. Kart fotoğrafları, üst çiçekli süsleme ve logo kaynağı eksik. |
| 02 | Etkinliğini Seç | `02_etkinligini_sec.png` | `DeliveryHome._eventsPage` | Altı etkinlik, iki sütun ve müşteri alt menüsü var. Referanstaki altı etkinlik fotoğrafının kaynak dosyaları yok. |
| 03 | Mekânını Ekle | `03_mekanini_ekle.png` | `RoomPhotoPage` | Galeri, kamera, kullanıcı ölçüsü ve analiz bağlı. Boş durum galeriden gerçek fotoğraf bekler. Tipografi ve boşluk cihazda karşılaştırılacak. |
| 04 | Mekân Analizi | `04_mekan_analizi.png` | `RoomAnalysisPage` | Üç katman, yanlış kutuyu kaldırma ve tasarıma geçiş var. YOLOE güvenilir perde bulursa Eşyalar açıkken kutu ve kumaş maskesini gösterir. Maske sınırını çizerek düzeltme ve referans alt menü/çerçeve farkı açık. |
| 05 | Organizasyonunu Tasarla | `05_organizasyonunu_tasarla.png` | `DekoraEditorPage` | Canlı yerleşim, ürün, toplam ve örtüşme uyarısı var. Orijinal oda fotoğrafındaki maskeli perdeye dokunup Renk ile 06 açılabilir. Referanstaki dekor görselleri, kategori şeridi ve önizleme içi AR düğmesi yerleşimi farklı. |
| 06 | Rengini Değiştir | `06_rengini_degistir.png` | `DecorColorPage` | Mevcut oda fotoğrafı ve dekor katmanları önizlenir. Renk seçimi yalnız seçili üründe veya görseldeki otomatik perde maskesinde önizlenir. Uygula ve Vazgeç seçenekleri ile şeffaflık menüsü vardır. |
| 07 | Akıllı Öneriler | `07_akilli_oneriler.png` | `DesignSuggestionsPage` | 07 referans düzeniyle canlı tasarım ve öneri önizlemeleri, ölçü/bütçe alanları, uyarı, uygula, İlham ve alt menü var. Örnek sahne yerine mevcut tasarım kullanılır. |
| 08 | Evimde Gör | `08_evimde_gor.png` | `EvimdeGorPage` | 7 Aralık 2026 A50 kabulünde bir AR oturumunda yazı düz okundu. Yerleşim sekiz saniye sonrasında kaldı, mavi rehber gizlendi ve Kaydet açıldı. Kamera ve dekor içeren PNG Galeri’de açıldı. Sıfırla dekoru kaldırdı, rehberi geri getirdi ve Kaydet’i kapattı. |
| 09 | Tasarım Özeti | `09_tasarim_ozeti.png` | `DesignSummaryPage` | 09 referans düzeniyle mevcut tasarım önizlemesi, ürün fotoğrafları ve canlı satır/toplam tutarları gösterilir. Fiyatı bilinmeyen ürünler belirtilir. Paylaşım ve editöre dönüş korunur. |
| 10 | Tasarımlarım | `10_tasarimlarim.png` | `SavedDesignsPage` | Referans düzeniyle gerçek kayıtlar aranır ve açılır. Kayıtlı önizleme, taslak tarihi ve bilinen toplam gösterilir. Kapaksız eski kayıtlar yer tutucu kullanır. Güncel görünüm için A50 kontrolü bekleniyor. |
| 11 | Talepler | `11_talepler.png` | `RequestsPage` (`DeliveryHome._requestsPage`) | Referans düzeninde gerçek paket kimliği, kapak, etkinlik, toplam ve adet gösterilir. Pakette varsa `colorApprovalStatus` ve `status` korunur. Renk onayı eksikse “Belirtilmemiş”, durum eksikse “İçe aktarıldı” gösterilir. Güncel görünüm için A50 kontrolü bekleniyor. |
| 12 | Profil | `12_profil.png` | `ProfilePage` (`DeliveryHome._profilePage`) | Çiçekli başlık, rol seçici, kayıtlı iletişim kartı ve çerçeveli menü referansa göre düzenlendi. Dekoratif fotoğrafta mevcut Söz / Nişan görseli kullanılır. Güncel görünüm için A50 kontrolü bekleniyor. |
| 13 | Organizasyon Fotoğrafı | `13_organizasyon_fotografi.png` | `OrganizerPhotoPage` | Referans düzeninde gerçek fotoğraf önizlemesi, etkinlik seçimi, giriş düğmeleri, kontrol notu ve alt menü var. Parçaları Bul, seçilen fotoğrafla mevcut SAM akışını açar. Fotoğraf seçilene kadar seçim alanı gösterilir. Güncel görünüm için A50 kontrolü bekleniyor. |
| 14 | Bulunan Parçalar | `14_bulunan_parcalar.png` | `_PartsPage` | Fotoğraf kutusu ve satır aynı SAM adayına bağlı. YOLO/YOLOE tespitiyle eşleşen kesitler ad ve kategori alır. Belirsiz kesitler “Kategori seç” ile işaretsiz gelir. Parça Ekle, Düzenle ve onay korunur. A50 kontrolü bekleniyor. |
| 15 | Ürün Bilgileri | `15_urun_bilgileri.png` | `ProductInfoPage` | Gerçek kesit krem fonda gösterilir. Önerilen ad ve kategori düzenlenebilir. Yeni kayıtta ölçü, fiyat ve stok boş başlar. Form mevcut katalog kaydını kullanır. Güncel görünüm için A50 kontrolü bekleniyor. |
| 16 | Firma Kataloğu | `16_firma_katalogu.png` | `CatalogPage` (`DeliveryHome._catalogPage`) | Referans düzenindeki iki sütunlu kartlarda kayıtlı kesit, ürün adı, fiyat, stok ve renkler gösterilir. Etkinlik filtreleri, düzenleme ve paket işlemleri mevcut akışlarına bağlıdır. Güncel görünüm için A50 kontrolü bekleniyor. |
| 17 | İlhamlar | `17_ilhamlar.png` | `InspirationPage` (`DeliveryHome._openInspiration`) | Referans düzenindeki kartlar kayıtlı katalog verisini ve favorileri kullanır. Referanstan ayrılan fotoğraflar boş katalogda dekoratif gösterilir. Güncel görünüm için A50 kontrolü bekleniyor. |

## Yazılı gereksinimin görsele üstün geldiği düzeltmeler

- 08 — Evimde Gör: görseldeki “AR ile gerçek boyutta görün” metni
  kullanılmayacak. Kodda “Dekoru kendi alanında görüntüle” ve temsili ölçek
  uyarısı kullanılacak.
- 13 — Organizasyon Fotoğrafı: görseldeki “Ana Parçaları Bul” ve “İkincil
  Fotoğrafı Değiştir” etiketleri sırasıyla “Parçaları Bul” ve “Fotoğrafı
  Değiştir” olarak uygulanacak.
- Maketlerdeki ek zil, sepet ve beşli alt menüler gereksinim değildir. Müşteri
  alt menüsü Keşfet/Tasarımlarım/Profil; firma alt menüsü
  Katalog/Talepler/Profil olacaktır.
- Maketlerde aynı akışta farklı görünen oda ve dekorlar gerçek uygulamada aynı
  `RoomPhoto`/`RoomAnalysis` ve aynı tasarım kimliğiyle korunacaktır.

## Görsel denetim sonucu

17 dosyanın 17'si açıldı ve ilgili 01–17 ekranıyla eşleştirildi. Eksik,
okunamayan veya hangi ekrana ait olduğu belirsiz görsel yoktur.
17 ekran Flutter açılış yollarına eşlendi ve Samsung A50 debug sürümünden
ekran görüntüleri alındı. Numara bazında yan yana görüntüler Git dışında,
`experiments/room-analysis/output/delivery-a50/01-karsilastirma.jpg`
ile `17-karsilastirma.jpg` arasında. Tablo cihaz görüntüleriyle birlikte
okunmalıdır. Gerçek verisi olmayan katalog, talep ve ilham ekranlarında
örnek kayıt kullanılmadı. 10'daki eski kayıt yeni bir kapak görseli içermez.

03–05'te R02 gerçek analiz sonucunda dört eşya kutusu ve yerel oda boşaltma
reddi görüldü. 05 orijinal arka planla açıldı ve taht koltukla örtüşünce
uyarı gösterdi. 08'de canlı kamera ve yüzey arama durumu görüldü.
13–15'te F03 gerçek SAM adayları ve ürün giriş formu görüldü. 08'de yazı,
sabitleme, üç oturum ve Galeri kaydı fiziksel kabul bekliyor. 11, 16 ve
17 için gerçek paketle dolu durumun ekran görüntüleri ayrıca açık.
