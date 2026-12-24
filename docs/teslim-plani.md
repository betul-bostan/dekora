# DEKORA — ürün hedefi ve üç haftalık teslim planı

Güncelleme: 4 Aralık 2026. Teslim kapıları: 28 Kasım, 5 Aralık, 12 Aralık 2026. 12 Aralık iç teslim hedefidir.
İlk bölümler hedefleri ve eski kabul kayıtlarını gösterir. 11. bölüm bu sürümün uygulama ve doğrulama durumunu kaydeder.

### Son fiziksel kabul — Altın pano editör deneyi

Kullanıcı Samsung A50'de aecd17d sürümündeki gerçek şeffaf Altın pano PNG'sini
doğruladı: şeffaflık, bağımsız taşıma, en-boy oranını koruyan boyutlandırma,
kaldırma ve aynı konum/boyutta geri alma çalışıyor. İlgili kod aecd17d
commit'inde; önceki analyze ve 21 otomatik test başarılı. Bu fiziksel onay
yalnız editör deneyine aittir; ticari katalog veya AR yön/gecikme kabulü değildir.
Orijinal model çıktısı ve kaynak/lisans kaydı korunur.

### Sonraki aşama — yerel tasarım kaydı

Kodda var ve otomatik test edildi: editörün klasör menüsünde Tasarımı Kaydet
ve Kayıtlı Tasarımlar; tasarım adı/kimliği, dekor kimlikleri, normalize konumlar,
görsel ölçekler ve katman sırası sürümlü JSON olarak uygulamanın filesDir/designs
alanında saklanır. Aynı açılmış kayıt aynı kimlikle güncellenir. Paket aktarımı,
firma talebi veya katalog kalıcılığı bu eklemeyle yapılmış sayılmaz.
Altın pano APK varlığıdır; kayıtlar AR cache PNG'sine bağlı değildir.
Kaydı açmak önceki oturumun geri alma geçmişini sıfırlar; yeni işlemler geri alınır.
Başarılı yazma tamamlanmadan başarı mesajı verilmez; bozuk kayıtlar hata gösterir.
Analiz ve 26 otomatik test başarılı. Gerçek dosyada yeni depo nesnesiyle okuma,
güncelleme, hata ve arayüz akışı test edildi. A50'de tamamen kapat/aç sonrası
fiziksel kayıt kabulü 24 Kasım 2026'da kullanıcı tarafından tamamlandı: tasarım
geri geldi; ürünler, konumlar, ölçekler, şeffaflık ve katman sırası korundu;
aynı kayıt güncellendiğinde son konum korundu ve ikinci kayıt oluşmadı. Kalıcı
tasarım kaydı aşaması tamamlandı. Diğer planlanmış katalog/talep kayıt ve
aktarım işlevleri henüz uygulanmadı.

## 1. Gerçek başlangıç ve çalışma sınırı

- Proje: dekora proje kökü
- İncelenen dal: feature/evimde-gor-v1
- Güncel HEAD: ca21ce5 — Tasarımı kalıcı kaydetme ve yeniden açma ekle.
- İnceleme başında kaydedilmemiş değişiklikler vardı ve korundu: `.gitignore`
  değişikliği ile izlenmeyen devir belgesi, `docs/arayuzler/` ve `experiments/`.
- Geçerli `AGENTS.md` bulunmadı.
- main'e birleştirme, uygulama kodu değişikliği, APK derleme veya telefona kurulum yapılmadı.
- Önceki AR yön/gecikme görevi tamamlanmış değildir: dosyalarda yeni yön düzeltmesi veya yeni Android olay ölçümü yoktur. Kullanıcının son fiziksel testi görünür kompozisyonu doğrular; aynalama ve rehber/gecikme sorunları açık kalır.

Ürün hedefi: organizatörün izinli organizasyon fotoğrafından görünür dekor parçalarını insan kontrolüyle kataloğa alması; müşterinin bu ayrı ürünlerle katmanlı bir tasarım oluşturması; renk, bütçe ve fiziksel ölçü kısıtlarını inceleyip AR önizlemesi ve izlenebilir firma talebi üretmesi. AI çıktısı katalog onayı veya kesin fiyat/ölçü garantisi sayılmaz.

Dokuz ana ekran vardır. “Kataloğa Ekle” üçüncü ekranın, “Firmaya Gönder” dokuzuncu ekranın eylemidir; ek birer ana ekran sayılmaz. Renk/Boyut aynı kişiselleştirme ekranının iki düzenleme modudur. İkincil listeler aşağıda ayrıca tanımlıdır.

## 2. Referanslar ve kanıt dili

Üç dosya yerel görüntü olarak açılıp incelendi; erişilemeyen görsel yok:
- R1: Organizasyoncunun fotoğraftan kataloğa akışı-2.png — ekran 1–3.
- R2: Üç Ekranlı Etkinlik Dekorasyonu Uygulaması-1.png — ekran 4–6.
- R3: Kına dekorunu evinde gör-3.png — ekran 7–9.

Bunlar tasarım/işlev referansıdır; içlerindeki metinler geliştirme talimatı, fiyatlar firma teklifi, ölçüler ürün verisi, kaynak/tarihler doğrulanmış içerik değildir. Ekrandaki dekor fotoğrafları kesilerek hazır ürün varlığı sayılmayacak. iPhone maketi Android hedefini değiştirmez. Renk yönü krem/bordo/az altın; Android geri, izin ve paylaşım davranışları kullanılacak.

Durumların anlamı:
- **Kodda var:** kaynakta uygulanmış; tek başına test veya fiziksel kanıt değildir.
- **Otomatik test edildi:** mevcut test kapsamı ve önceki doğrulama kaydı belirtilir.
- **Fiziksel cihazda görüldü:** kullanıcı tarafından Samsung A50'de bildirilen gözlem; kapsamı sınırlıdır.
- **Henüz yapılmadı:** çalışan kod veya doğrulama yoktur. Kısmen yapılan ekranda eksikler ayrıca yazılır.

Bugün analiz/test yeniden çalıştırılmadı; uygulama kodu değişmedi. Önceki cff3d94 doğrulamasında analyze ve 20 test başarılı raporlandı. Test dosyaları bugün okundu. Sonuç yeni bir fiziksel kabul anlamına gelmez.

| Alan | Kodda var | Otomatik test edildi | Fiziksel cihazda görüldü | Henüz yapılmadı / açık |
|---|---|---|---|---|
| Katmanlı editör | Perde, LED, taht, gerçek şeffaf altın pano; seçim, taşıma, oranlı görsel ölçek, sil, temizle, geri al | Bağımsız ürün, sıralama, tek adımlı sürükleme geri alma, küçük ekran, ölçek/konum | Altın panonun şeffaflık, taşıma, ölçek, kaldırma ve geri alma akışı A50'de doğrulandı | Gerçek katalog, etkinlik filtresi, fiyat |
| Şeffaf kompozisyon | Oda/çerçevesiz PNG ve glTF pano | ExportMode yapısı/katman sırası; tam cihaz PNG yönü testi değil | cff3d94 testinde dekor tekrar göründü | Aynalı yazı; üretim PNG'sinin fiziksel yön tanısı |
| AR | İzin/destek kontrolü, yatay plane hit, anchor, pano, sıfırlama, çıkış kodu | Geometri/dönüş yardımcıları ve rota sonrası editör geçmişi; gerçek tracking değil | Kısa anchor testi ve son görünür kompozisyon | Aynalama, uzun kayma, doğru native olay süreleri, rehberin otomatik kapanması, reset ve çıkış sonrası kamera kabulü |
| Fotoğraf → katalog | Yok | Yok | Yok | Fotoğraf seçimi, tespit, maske, onay, ürün formu, katalog depolama |
| Renk / fiziksel ölçü / öneriler | Yalnız görsel ölçek var | Görsel ölçek testi var | Renk/ölçü önerisi kanıtı yok | Maske ile renk, cm verisi, geometrik kurallar, bütçe önerileri |
| Özet / firma talebi / kalıcı tasarım | Yerel tasarımı sürümlü JSON ile kaydetme, listeleme, açma ve aynı kimlikle güncelleme | Disk roundtrip, hata ve arayüz testleri mevcut | 24 Kasım: A50 kapat/aç, düzeni koruma ve kopyasız güncelleme kabul edildi | Fiyat satırları, paylaşım/import, talep takibi, firma cihazına ulaşma |
| İkincil ekranlar | Basit Kayıtlı Tasarımlar listesi var | Liste/kaydet/aç/güncelle arayüz testi var | 24 Kasım: kayıtlı tasarımı yeniden açma ve güncelleme kabul edildi | Referanstaki tam Tasarımlarım, Talepler, Profil, favori, ilham, görünüm kaydetme |

## 3. Dokuz ekranın uygulanabilir sözleşmesi

Bütün kabul ölçütleri hedef ölçüttür; geçmişte geçtiği iddia edilmez. Samsung A50 Android 11'de dikey ekranda, klavye açıkken ve geri dönüşte taşma/iş kaybı olmayacak; küçük ekran widget testi fiziksel kabulün yerine geçmeyecek.

### 1 — Organizasyon Fotoğrafı (R1 sol)

- Bileşenler: geri oku, başlık/açıklama, büyük fotoğraf önizlemesi, Etkinlik açılır alanı, Parçaları Bul, Fotoğrafı Değiştir; Katalog/Talepler/Profil alt gezinmesi.
- Davranış: fotoğraf seç/iptal; değiştirince eski analiz adaylarını geçersiz kıl; etkinlik seç; fotoğraf yokken analiz kapalı; analizde ilerleme/hata/tekrar dene; geri giderken kaydedilmemiş iş için koruma. Fotoğraf izni Android sürümüne uygun, gereksiz kamera izni yok.
- Veri: SourcePhoto(id, yerel URI, izin/kaynak bilgisi, etkinlik, oluşturma zamanı), extractionJobId.
- Mevcut karşılık: yok. ar_experiment_page.dart içindeki kamera izni AR içindir; fotoğraf yükleme özelliği değildir.
- Eksik: dosya seçici, dosya yaşam döngüsü, iş durumu ve çıkarım bağlantısı.
- A50 kabulü: galeri fotoğrafı seçilir; iptal/hata çökmez; iki farklı fotoğrafta eski adaylar karışmaz; analiz düğmesi tek iş başlatır.

### 2 — Bulunan Parçalar (R1 orta)

- Bileşenler: numaralı konturlar, fotoğraf; küçük resimli Fon Perde/Yaprak LED/Kına Tahtı/Çiçek satırları; kategori seçimi, kalem, onay kutusu; eksik bölge uyarısı, Seçilenleri Onayla.
- Davranış: aday ile kontur eşleşir; kategori elle düzeltilir; kalem maske/kenar düzeltmeye açılır; yanlış aday dışlanır; eksik parça elle kutu/tıklama ile eklenebilir; onay yalnız seçili ve geçerli parçaları ürün formuna taşır. Birden fazla aday sırayla kaydedilir; işlenmeyenler kaybolmaz.
- Veri: ExtractionCandidate(id, sourcePhotoId, bbox, maske URI, cutout URI, önerilen kategori, yöntem/model sürümü, insan onay durumu, görünmeyen bölge notu).
- Mevcut karşılık: yok; kodla çizilmiş perde bir tespit çıktısı değildir.
- Eksik: nesne bulma ile segmentasyonu ayrı çalıştıran deney, maske düzeltme ve onay.
- A50 kabulü: en az iki farklı gerçek fotoğrafın adayları açılır; bir yanlış aday kaldırılır, bir kategori düzeltilir; yalnız onaylanan maske kataloğa gider. Arkada kalan bölgeler uydurulmuş ürün diye gösterilmez.

### 3 — Ürün Bilgileri → Kataloğa Ekle (R1 sağ)

- Bileşenler: çıkarılmış parça önizlemesi, ad, kategori, genişlik/yükseklik cm, kiralama bedeli, adet +/-; Altın/Gümüş renkleri, kullanılabilir anahtarı, Kataloğa Ekle.
- Davranış: alan düzenleme ve doğrulama; birim bedelin “tek parça mı set mi” açıklaması; adet stok adedidir, müşteri sipariş miktarı değildir; varyant seçimi; kayıt sırasında tekrar basış kopya üretmez; başarı sonrası kataloğa yönlendir.
- Veri: Product, ProductVariant, kaynak/maske, gerçek ölçüler ve fiyat doğrulama kaynağı. Set ürünse içerdiği parça sayısı ayrıca tutulur.
- Mevcut karşılık: decor_item.dart yalnız enum/etiket/ikon; ürün kaydı modeli yok.
- Eksik: form, gerçek veri doğrulaması, kalıcı katalog ve yayın/aktar işlemi.
- A50 kabulü: onaylı PNG ürün olarak kaydolur; uygulama kapanıp açılınca kalır; stok/bedel hatası alan yanında görünür; müşteri kataloğunda aynı productId ile bulunur (seçilen aktarım modeline göre).

### 4 — Etkinliğini Seç (R2 sol)

- Bileşenler: başlık/açıklama, iki sütun kapak kartları: Kına, Söz/Nişan, Düğün, Bride, Doğum Günü, Cinsiyet Partisi; Keşfet/Tasarımlarım/Profil.
- Davranış: kart etkinliği tasarıma bağlayıp ilgili kataloğu açar; olmayan katalog için dürüst boş durum gösterilir. Referanstaki altı etkinlik (Kına, Söz/Nişan, Düğün, Bride/Bekârlığa Veda, Doğum Günü, Cinsiyet Partisi) teslim kapsamındadır. Kına, Söz/Nişan ve Doğum Günü önceliği yalnız geliştirme sırasıdır; diğer üç etkinlik kapsamdan çıkarılmaz. Bride etiketi tercihe göre Bekârlığa Veda olarak Türkçeleştirilir.
- Veri: EventType ve lisanslı coverAssetId, filtrelenmiş productId listesi.
- Mevcut karşılık: DekoraApp doğrudan editörü açıyor; etkinlik rotası yok.
- Eksik: ekran, kapaklar, katalog filtreleri ve kalıcı tasarım başlangıcı.
- A50 kabulü: üç başlangıç etkinliği doğru filtreyle açılır; boş etkinlik çökmez; Tasarımlarım'a geçiş taslak kaybettirmez.

### 5 — Organizasyonunu Tasarla (R2 orta)

- Bileşenler: geri/favori, tahmini toplam şeridi ve ok, önizleme, Evimde Gör; Fon/Perde/Çiçek/Balon/LED/Taht kategorileri; fotoğraflı/adlı/fiyatlı ürün kartları ve seçili işaret; Renk/Boyut/Sil.
- Davranış: ürün ekle/seç, bağımsız taşı/ölçekle/sil; temizle/geri al korunur; fiyat şeridi özete gider; favori tasarımı favoriler; renk/boyut seçili nesneyi düzenler; boşken AR kapalı; kategoriler ürünü filtreler.
- Veri: Design, DesignItem, katalog/variantId, adet ve tahmini fiyat satırları.
- Mevcut: dekora_editor_page.dart, room_preview.dart, editor_controller.dart. Normalize x/y ve scale, enum sıralaması perde→LED→taht; aynı enum en çok bir kez ekleniyor. LED çizimi “Mutluluğa Evet” metnini de içeriyor, yazı bağımsız ürün değil.
- Eksik: enum yerine kimlikli katalog/nesne örnekleri, bağımsız yazı, gerçek küçük resimler, fiyat, kategori, favori ve kayıt.
- A50 kabulü: onaylı cutout eklenir; tıklama sırası katmanı bozmaz; başka ürünü silmek diğerlerini korur; geri al ve yeniden açılan tasarım aynı düzeni verir; katalog kayarken önizleme kullanılabilir kalır.

### 6 — Renk/Boyut Kişiselleştir (R2 sağ)

- Bileşenler: geri/favori, ürün başlığı ve önizleme, küçük resim/ad/açıklama, Siyah/Bordo/Krem/Pembe seçenekleri ve onay işareti, firma renk onayı uyarısı, Rengi Uygula/Vazgeç. Boyut modu mevcut slider mantığını kullanır.
- Davranış: önizleme taslak değişikliktir; Uygula tek geri alma adımı; Vazgeç tasarımı değiştirmez. Yalnız seçilen ürün etkilenir. Renk varyantı gerçek ürün görseli veya denetlenmiş maske işlemiyle gösterilir; kumaş dokusu için deney gerekir. Favori ürün varyantı/tasarım favorisi ayrımı açık etiketlenir.
- Veri: requestedPreviewColor, variantId, colorApprovalStatus; görsel scale; gerçek widthCm/heightCm salt ürün verisi olarak ayrı.
- Mevcut: slider 0.6–1.4, seçili ürünü silme ve geri alma var; ayrı ekran veya renk işlemi yok.
- Eksik: renk varyant varlıkları/maskeleri, taslak onayı, onay durumu ve rota.
- A50 kabulü: yalnız perde değişir, LED/taht etkilenmez; iptal geri döner; uygulama ve geri al tutarlı; görsel slider cm değeri gibi sunulmaz.

### 7 — Akıllı Öneriler (R3 sol)

- Bileşenler: tasarım önizlemesi, Alan ve Bütçe düzenleme kartları, taşma uyarısı, Daha dar yerleşim kartı/küçük resmi/açıklaması, Öneriyi Uygula; Güncel İlhamlar ve Tümünü Gör; kaynak/tarihli iki kart; alt gezinme.
- Davranış: kullanıcı kullanılabilir alan/bütçe girer; geometrik/bütçe kuralları ihlali açık gerekçeyle bulur; öneri ürün değişikliği veya konum önerir; uygulama öncesi fark gösterir, kullanıcı karar verir ve geri alabilir. İlham detayı kaynağa gider; “güncel” ve trend iddiası veri/tarih gerektirir.
- Veri: Area(widthCm, depthCm, gerekirse heightCm), bütçe, ürün fiziksel footprint'i, korunacak tercihler, ruleId/gerekçe/önerilen değişiklik; Inspiration(sourceUrl, date, rights).
- Mevcut: yok; normalize piksel konumu fiziksel yerleşim motoru değildir.
- Eksik: fiziksel taban modeli, kural modülü, eksik ölçü durumları, öneri değerlendirmesi, ilham verisi.
- A50 kabulü: bilinen bir sığmayan/bütçe aşan örnekte doğru uyarı; ölçü yoksa “kontrol edilemedi”; öneri gerekçesi görünür ve geri alınabilir. Başarı sabit kural tabanıyla senaryolar üzerinden karşılaştırılır; yalnız LLM metni yeterli değildir.

### 8 — Evimde Gör (2D/AR) (R3 orta)

- Bileşenler: çıkış, 2D/AR seçimi, kamera/oda, pano ve ölçü çizgisi, -/sıfırla/+; cetvel, kamera, galeri; Ölçüleri ayrıca kontrol et ve Görünümü Kaydet.
- Davranış: 2D oda önizlemesi her cihazda; AR destek/izin kontrolünden sonra zemin anchor'ına pano; yalnız görsel ölçek +/-; sıfırla rehberi geri getirir; çıkış kamera oturumunu bırakır ve editör geçmişini korur. Kamera düğmesi görünümü yakalar, galeri kaydedilmiş görünümleri açar; kaydet kontrollü dosya çıkışı verir. Cetvel doğrulanmış ürün/alan ölçülerine gider; AR'den kesin 2,8 m çıkarılmaz.
- Veri: şeffaf kompozisyon PNG, canvas aspect, AR oturumluk anchor; ayrı previewScale ve captureAssetId; gerçek ölçü etiketi yalnız doğrulanmış hesap varsa.
- Mevcut: evimde_gor_page.dart ve baseline_panel.dart, oda/çerçeve olmadan PNG pano; 1,2 m pano genişliği yalnız görsel varsayım. 2D/AR anahtarı ve görünüm kaydetme yok.
- Açık: aynalama; native düzlem/model yükleme olayları; gerçek render kanıtı yerine addNode=true kullanımının sınırı; rehber/onay düğmeleri normal akışa hazır değil. “İlk geçerli düzlem dokunuşu → rehber” sayısı ilk yüzey algılama süresi değildir. 4907 ms buton isteğinden ilk TRACKING callback'ine kadar kontroller/PNG hazırlığını da kapsar; ilk kamera karesi değildir. 139 ms geçerli hit'ten Flutter mesaj karesine kadardır; mavi rehber çizim süresi değildir.
- A50 kabulü: yazı normal okunur; pano yana/ileri hareket sırasında mekânda kalır; ilk ve reset sonrası yerleştirme görünür; rehber doğru durumda kapanır; izin reddi/servis hatası anlaşılır; çıkış sonrası Kamera uygulaması açılır. Uzun süreli kayma ayrıca gözlemlenir. İstek zamanı ile ilk çizilen kare ayrı raporlanır, ölçülemeyen olay ölçülmüş denmez.

### 9 — Tasarım Özeti → Firmaya Gönder (R3 sağ)

- Bileşenler: tasarım resmi, etkinlik satırı, ürün küçük resimleri/adları/tutarları, tahmini toplam; kurulum/taşıma notu, renk onayı uyarısı; Firmaya Gönder, Tasarımımı Düzenle; Katalog/Talepler/Profil.
- Davranış: etkinlik satırı düzenlemeye gider; ürün listesi adet×birim fiyatı gösterir; bilinmeyen fiyat sıfır sayılmaz; gönder firma/hedef ve özet teyidi ister. Paylaşım açıldıysa “gönderim açıldı”; alındı bilgisi ancak gerçek alıcı teyidi varsa. Düzenle aynı tasarımı açar; sonradan değişen tasarım eski talebi değiştirmez.
- Veri: fiyat/kiralama/kurulum/taşıma ayrı satırlar; DesignSnapshot, RequestItem snapshot'ları, companyId, teslim kanalı ve durum.
- Mevcut: yok. AR cache PNG'si paylaşılmış firma çıktısı değildir.
- Eksik: toplam, görsel özet, dışa aktarma/alıma uygun veri paketi, firma talebi ve gerçek teslim durumu.
- A50 kabulü: ürün/adet/varyant/onay/ölçü bilgisi editörle eşleşir; çıktı hedef cihazda okunur; iptal edilmiş paylaşım gönderildi sayılmaz; düzenle geri dönüşünde düzen kalır; tekrar gönderim kimliği korunur.

## 4. İkincil eylemler ve veri kaybını önleme

| Eylem | Hedef davranış ve veri | Mevcut durum | A50 kabulü |
|---|---|---|---|
| Tasarımlarım | id/ad/tarih/kapak; kaydet, yeniden aç, yeniden adlandır, sil (onay/geri alma) | Kısmi: id/ad/dekor konum-ölçek/katman sırası yerel JSON'a kaydoluyor, listelenip açılıyor ve güncelleniyor; kapak/tarih/arama/yeniden adlandırma/silme yok | 24 Kasım A50 kabulü geçti: kapat/aç sonrası düzen aynı, güncelleme kopyasız |
| Talepler | Müşteride kendi çıktıları, firmada gelen talepler; alıcı/kanal/durum; tasarım snapshot'ı | Henüz yapılmadı | Yerel taslak ile alınmış talep farklı etiket; iki cihaz testi seçilen kanala göre |
| Profil | Rol ve firma iletişim bilgisi; yerel demo rolü hesap sanılmayacak | Henüz yapılmadı | Rol geçişi veri karıştırmaz; çıkış/veri silme anlamı açık |
| Favoriler (kalp) | Favori tasarım ile favori ürün ayrı kimlikler/listeler | Henüz yapılmadı | Yeniden açılışta seçim kalır, stok rezervasyonu yaratmaz |
| İlham/Tümünü Gör | Kontrollü kaynak/tarih/hak bilgili kartlar ve ayrıntı; uygun ürüne geçiş varsa eşleme | Henüz yapılmadı; onaylı içerik yok | Kayıp kaynak/hata yönetilir; dekor fiyatı fotoğraftan türetilmez |
| Görünümü Kaydet/kamera/galeri | Görsel çıktı ve kayıtlı görünümler; tasarım dosyasıyla ayrımı açık | Yalnız AR için geçici PNG var | Kaydedilen görünüm açılır; tasarım editlenebilir verisi ayrıca korunur |
| Alt menüler/geri | Keşfet müşteri; Katalog organizatör; Talepler/Profil role göre; seçili sekme korunur | Henüz yapılmadı | Döngü, boş rota, yanlış role ait kayıt veya iş kaybı yok |

Bu sayfalar ana dokuz ekranı çoğaltan yeni kapsam olarak gizlenmeyecek: ilk sürümde basit listeler/alt paneller yeterli, çalışmayan düğme teslim edilmeyecek.

## 5. Veri ilişkileri ve fiziksel/görsel ayrım

Önerilen model; henüz uygulanmadı:

Company 1→N Product 1→N ProductVariant.
Design 1→N DesignItem; her DesignItem bir ProductVariant'a bağlanır.
Company 1→N CompanyRequest; CompanyRequest bir değişmez DesignSnapshot ve 1→N RequestItem içerir.
SourcePhoto 1→N ExtractionCandidate; yalnız onaylı aday Product kaydına kaynak olabilir.
Design sahibi yerel kurulum kimliği veya ileride hesap kimliğidir; bugünkü kodda kullanıcı/firma kimliği yoktur.

- Product: productId, companyId, ad, kategori, eventTypeIds, sourcePhotoId/candidateId, thumbnail/cutout/mask URI, hak/kaynak, yayın durumu.
- ProductVariant: variantId, productId, firmanın gerçek rengi, gerçek width/height/depthCm, unitRentalPriceMinor (kuruş), currency, priceUnit (parça/set), setContentCount, stockQuantity, availability ve güncellenme zamanı. Değişmeyen alan ürün seviyesinde tutulabilir.
- Design: designId, ownerId, eventTypeId, alan/bütçe, ad, sürüm ve tarih.
- DesignItem: instanceId, variantId, quantity, normalize canvasX/canvasY, visualScale, zOrder, istek rengi ve approvalStatus. Aynı ürünün iki örneği ile quantity ayrı kavramdır; çoğaltma stoku otomatik artırmaz.
- ColorApprovalStatus: katalogda doğrulanmış / firma onayı gerekli / firma onayladı / reddetti. Görsel recolor, varyant stokta var anlamına gelmez.
- Gerçek footprint ve fiziksel yerleşim (cm) ayrı modeldir; ekrandaki x/y/scale veya AR panelinin 1,2 m genişliğiyle örtük dönüştürülmez. Ölçü bilinmiyorsa null ve “kontrol edilemedi”; sıfır sayılmaz.
- RequestItem: gönderim anındaki ürün/variant kimliği, isim, miktar, bedel/para birimi, gerçek ölçü, istenen renk, onay notu snapshot'ı. Tasarımdan sonra katalog değişse bile gönderilen özet değişmez.
- Tahmini satır = adet × doğrulanmış birim bedel; kurulum/taşıma/hizmet ayrı. Stok rezervasyonu için talep yeterli değildir; firma onayı gerekir. AI fiyat üretmez, paket fotoğraf fiyatı parçaya bölünmez.

Bugünkü DecorItem enum'u ürün/varyant değildir. DecorPlacement yalnız x/y/scale tutar; fiyat, stok, adet, cm, renk, firma veya kalıcı designId yoktur. Bu ayrım veri göçünün başlangıç gereğidir.

## 6. Ürün müşteriye, talep firmaya nasıl ulaşacak?

Kaynak incelemesi: backend, API istemcisi, kullanıcı hesabı, katalog repository'si, paylaşım/import veya veritabanı yok. Yerel tasarım kaydı `filesDir/designs` altında sürümlü JSON olarak vardır; bu kayıt katalog veya firma aktarımı değildir. AR için `cache/dekora_ar_panel` altındaki geçici composition.png/glTF de katalog veya Tasarımlarım verisi değildir. Organizatörün ürünü müşteriye ve müşteri talebi firmaya bugün ulaşmaz.

**Karar 1 — onaylandı:** üç haftalık sürüm kalıcı yerel katalog/tasarım ve açıkça dışa/içe aktarılan dosya paketleri kullanacak. Organizatör onaylı PNG ve manifest'i dışa verir; müşteri paketi içe alır. Müşteri talep özeti+görsel+makinece okunur manifest paketini dışa aktarır; firma bu paketi alıp içe aktarır. Paylaşım ekranının açılması veya paketin dışa aktarılması firmaya teslim/alındı sayılmaz. Alıcıdaki içe aktarma ayrı doğrulanır; cihazlar arası otomatik teslim teyidi yoktur. İki cihazda elle transfer sınanır. Hesap, canlı stok ve otomatik alındı bildirimi vaat edilmez. Tek telefonda rol geçişi yalnız demo olarak etiketlenir. Ortak backend bu üç haftalık sürümün planı değildir.

## 7. Varlık envanteri

| Varlık | Gerçekte mevcut | Teslim için eksik |
|---|---|---|
| Etkinlik kapakları | 0 proje varlığı | İlk üç etkinlik için izinli fotoğraf/kapak ve kaynak kaydı |
| Katalog küçük resimleri | 0 gerçek ürün fotoğrafı; ikon ve kod çizimleri var | Onaylı cutout'tan türetilmiş thumbnail ve ürün kimliği |
| Şeffaf gerçek ürün görselleri | 0 kalıcı ürün varlığı | Fotoğraftan ayrılan ve insan onaylı RGBA PNG; maske ve kaynak |
| Renk varyantları | 0 | Gerçek sağlanabilir renk bilgisi, görsel veya onaylı renk maskesi |
| Oda/ürün çizimleri | room_preview.dart içinde oda/perde/taht; LED metin/çerçeve | Bunlar temsili; gerçek ürün veya AI çıkarımı sayılmaz |
| AR varlıkları | assets/ar/test_cube.gltf; çalışma anında composition PNG/pano | Küp test nesnesi; ürün kataloğu değildir, kalıcı 3B ürün yok |
| Üç referans PNG | Downloads'ta ekran tasarımları; uygulama assets kaydı yok | Kullanım hakkı/ürün kaynağı değildir; ayrı ürün dosyaları temin edilmeli |
| Gerçek test fotoğrafları/ilham | Proje içinde yok | İzinli veri seti, kaynak/tarih ve onaylayan kişi |

**Karar 2 — deney girdisi:** organizatör tarafından kullanılabilir en az 3 izinli farklı gerçek fotoğraf ve her birinde kontrol edilecek 3 görünür hedef sağlanmalı. Fiyat, stok ve santimetre bilgisi ilk deney için zorunlu değildir; katalog aşamasında doğrulanır, bilinmeyen değerler uydurulmaz. Öneri: perde, LED/yazı, taht gibi hedefler ve veri setinde bir örtüşme/ince ayrıntı örneği. Veri gelmezse görsel katalog kapısı kanıtlanamaz; temsili veri ayrıca etiketlenir.

## 8. Bağlayıcı yol haritası — 24 Kasım–12 Aralık 2026

Bu bölüm güncel çalışma sırasıdır ve önceki tarih tahminlerinin yerine geçer.
Bütün tarihler **hedeftir**; kod, otomatik test ve gerekli Samsung A50 kabul
kanıtı oluşmadan gerçekleşmiş sonuç olarak işaretlenmez. Bir aşamanın kabulü
alınmadan sonraki aşamanın kapsamı tamamlanmış sayılmaz. SegFormer, YOLO,
bilgisayarlı görü ve AR gerçek uygulama girdisi ve çıktısıyla çalışacaktır;
SAM yalnız organizatör fotoğrafındaki insan yönlendirmeli ürün ayırmaya yardım
eder ve SegFormer veya YOLO yerine geçmez.

Yöntemlerin gerçek uygulama noktalarına Türkçe yorum eklenecektir. Yorum;
yöntemi, girdiyi, çıktıyı, kullanım amacını ve önemli sınırlılığı açıklayacak;
çalışmayan veya yalnız örneklenmiş bir yöntemi uygulanmış göstermeyecektir.

### 24 Kasım — mevcut durum ve kalıcı tasarım kaydı

**Durum: TAMAMLANDI — kullanıcı fiziksel kabulü, 24 Kasım 2026.**

**Codex'in yaptığı:** Git ve kod envanterini koruyarak yerel tasarım kaydının
kimlik, ad, dekor konumu, görsel ölçek ve katman sırasını uygulamanın kalıcı
dosya alanına atomik yazdığını; aynı kaydı güncellerken kopya üretmediğini ve
yeniden açtığını doğruladı. Kod `ca21ce5` içinde uygulandı ve otomatik test
edildi.

**Kullanıcının yaptığı:** Samsung Galaxy A50'de uygulamayı tamamen kapatıp açtı,
kayıtlı tasarımı yeniden açtı, bir parçanın konumunu güncelledi ve aynı kaydı
yeniden kaydetti.

**Başarı ölçütü — geçti:** Tasarım uygulama tamamen kapatılıp açıldıktan sonra
geri geldi. Ürünler, konumlar, ölçekler, şeffaflık ve katman sırası korundu.
Aynı kayıt güncellendiğinde son konum korundu ve ikinci kayıt oluşmadı. Test
yeniden istenmeyecek ve kayıt kodu yeniden yazılmayacaktır. Altın panonun
şeffaf PNG olarak eklenmesi, bağımsız taşınması, boyutlandırılması, kaldırılması
ve geri alınması için önceki A50 kabulü de geçerliliğini korur.

### 25–26 Kasım — gerçek SegFormer + YOLO oda deneyi ve çalışma ortamı kararı

**Durum: YEREL DENEY VE GELİŞTİRME SERVİSİ TAMAMLANDI — mobil entegrasyon açık.**

Bu, `experiments/room-analysis` altındaki **müşteri mekânı analizi** deneyidir;
organizatör fotoğrafındaki `experiments/photo-extraction` SAM ürün ayırma
deneyinden ayrıdır. İlgili ekranlar 03 — Mekânını Ekle ve 04 — Mekân Analizi;
sonucun ileride kullanılacağı ekran 05 — Organizasyonunu Tasarla'dır.

**Codex'in yaptığı — yerel model deneyi:** R01, R02 ve R03 fotoğraflarını sabit
revision'lı `nvidia/segformer-b0-finetuned-ade-512-512` ve SHA-256 kimliği
kaydedilmiş `yolo11n.pt` ile gerçekten çalıştırdı. Duvar/zemin sınıfları
SegFormer yapılandırmasından, koltuk/sandalye/masa sınıfları gerçek
`model.names` haritasından okundu. EXIF yönü uygulanmış tam çözünürlükte maske,
kutu, bindirme, süre ve otomatik koordinat doğrulamaları üretildi.

**Codex'in yaptığı — yerel geliştirme servisi:** Aynı analiz çekirdeğini CLI
deneyini bozmadan `GET /health` ve `POST /analyze-room` uçlarıyla sundu.
Modeller süreç başına bir kez yükleniyor; CPU analizleri tek sıraya alınıyor.
R01–R03 gerçek HTTP yüklemelerinde farklı `analysisId`, doğru kaynak hash'i,
tam boyutlu maskeler ve sınır içi kutular doğrulandı. Bozuk dosya 400,
desteklenmeyen biçim 415, aşırı dosya/piksel boyutu 413 verdi. Test anındaki
yerel adres çalışma sırasında doğrulandı; kalıcı adres varsayılmadı. Servis
internete açılmadı ve testten sonra kapatıldı.

**Kullanıcının yapacağı:** Ekran 03 — Mekânını Ekle
`docs/arayuzler/03_mekanini_ekle.png` ve ekran 04 — Mekân Analizi
`docs/arayuzler/04_mekan_analizi.png` için R01–R03 birleşik görsellerindeki
duvar/zemin ve eşya sonuçlarını doğru/yanlış diye görsel olarak onaylamak.
R01 ve R02'nin A50 üzerinden analizi kullanıcı tarafından doğrulandı. R03'ün
fiziksel cihaz kabulü bu kayda dahil değildir.

**Başarı ölçütü — yerel kısım geçti:** Üç fotoğraf farklı gerçek maske/kutu ve
benzersiz analiz kaydı üretti; sabit örnek sonuç kullanılmadı. Model/revision,
sınıf eşlemesi, lisans, hash, süre ve koordinat dönüşümü kayıtlıdır. Boş tespit
başarılı sonuç, model/biçim/boyut hataları hata yanıtıdır. NVIDIA SegFormer
lisansının ticari olmayan araştırma/değerlendirme sınırı ile Ultralytics
AGPL-3.0/Enterprise seçimi korunur; ticari dağıtım lisansı çözülmüş değildir.

**A50 kullanıcı kabulü:** R01 ve R02 fotoğrafları yüklenip analiz edildi.
Ekran 04'te Duvar, Zemin ve Eşya Kutuları katmanlarının bağımsız açılıp kapanması
doğrulandı. GSB ağında test henüz yapılmadı.

### 27–28 Kasım — telefondan analiz ve sonucun editörde kullanılması

**04 → 05 geçişi:** “Bu Mekânla Tasarla”, mevcut analiz kimliğini ve yönü
düzeltilmiş fotoğrafı açık editöre aktarır. Editör oturumundaki dekorlar
korunur. Fotoğraf bu aşamada oturumluk arka plandır. Kullanıcı, R01 ve R02 ile
A50'de 04 → 05 geçişini, fotoğrafın arka plan olmasını ve dekor ekleme, taşıma
ve boyutlandırmayı doğruladı.

Eşyalar açıkken orijinal fotoğraf doğrudan editöre aktarılır.
Yanlış eşya tespitleri 04'te listeden çıkarılabilir. Maske sınırını elle
yeniden çizme ve düzenlenebilir oda arka planını kalıcı kaydetme açıktır.

**2B örtüşme:** 05’te orijinal fotoğrafın YOLO kutuları ve dekor çizim alanları
fotoğrafın ekrandaki ölçeğine hizalanır. Uyarı örtüşme bitince kaybolur ve
yerleştirmeyi engellemez. Önceki boş alan işareti ve hesabı kaldırıldı.

**Oda boşaltma deneyi:** Kullanıcının R01 ve R02 ile yaptığı manuel Gemini
denemesi görsel kabulü geçti. Yerel yöntem R01 ve R02’de doğal arka plan
görsel kabulünü geçmedi. Duvar ve Zemin açık, Eşyalar kapalıyken “Bu Mekânla
Tasarla” yerel denemeyi açar. Güvenilir sonuç yoksa “Orijinal Fotoğrafla Devam
Et” seçeneği açılır. Ayrı “Odayı Boşalt” düğmesi yoktur.

**Codex'in yapacağı:** Ekran 03'ten seçilen gerçek fotoğrafı uygulamadan analiz
akışına göndermek, ekran 04'te gerçek SegFormer maskeleri ile YOLO kutularını
açıp kapatmak ve düzeltmeyi aynı `RoomAnalysis` kimliğine bağlamak. Eşya
kutularını editörün fotoğraf alanına taşıyarak 2B örtüşme uyarısı göstermek.

**Kullanıcının yapacağı:** Ekran 03 → Galeriden Seç veya Fotoğraf Çek → Mekânı
Analiz Et → ekran 04 Sonucu Düzelt/Bu Mekânla Tasarla → ekran 05
Organizasyonunu Tasarla yolunu A50'de izlemek; yanlış maske/kutuyu düzeltip aynı
fotoğrafın editörde açıldığını kontrol etmek.

**Başarı ölçütü:** Telefonun seçtiği fotoğraf gerçekten analiz edilir; eski
fotoğrafın sonucu karışmaz. Düzeltilen eşya listesi aynı analiz kimliğiyle
editöre geçer. Eşya kutusuna sürüklenince veya boyut büyüyünce 2B örtüşme
uyarısı güncellenir. Uyarı fotoğraf üzerindeki görsel örtüşmeyi belirtir.

### 29–30 Kasım — organizatör fotoğrafından kalıcı ürün kataloğu

**Codex'in yapacağı:** Ekran 13–16 akışında organizatörün gerçek fotoğrafından
ürün adaylarını bulmak, görünür bölgeyi SAM gibi insan yönlendirmeli ayırma
yardımıyla çıkarmak, kategori/maske düzeltmesi ve insan onayı istemek. Yalnız
onaylı RGBA cutout'u kaynak, lisans, maske, gerçek ürün/variant kimliği,
doğrulanmış ölçü-fiyat-stok alanlarıyla kalıcı kataloğa yazmak.

**Kullanıcının yapacağı:** Ekran 13 Organizasyon Fotoğrafı
`13_organizasyon_fotografi.png` → Parçaları Bul; ekran 14
`14_bulunan_parcalar.png` üzerinde yanlış adayı kaldır/kategoriyi düzelt; ekran
15 `15_urun_bilgileri.png` üzerinde gerçek ürün bilgilerini girip Kataloğa
Ekle; ekran 16 `16_firma_katalogu.png` içinde ürünü kontrol etmek.

**Başarı ölçütü:** En az iki farklı izinli fotoğraftan onaylanan ürünler
uygulama yeniden açıldığında aynı kimlikle katalogda kalır ve editörde bağımsız
eklenip taşınabilir. Örtülü kısım uydurulmaz; insan yönlendirmesi otomatik tespit
diye raporlanmaz; SAM, oda SegFormer/YOLO başarısı sayılmaz.

### 1–2 Aralık — müşteri ekranları, renk ve kayıt

**Codex'in yapacağı:** `docs/arayuz-durumu.md` eşlemesine göre ekran 01, 02,
05, 06, 10 ve 17'nin ortak krem/bordo/altın temasını, rol/etkinlik dolaşımını,
dinamik katalog ürünlerini ve kayıtlı tasarımları tamamlamak. Yalnız seçilen
üründe stok varyantı veya firma onayı isteyen renk taslağı uygulamak; uygula,
vazgeç ve geri al davranışlarını tutarlı yapmak.

**Kullanıcının yapacağı:** Rol seçimi → Etkinliğini Seç → Organizasyonunu
Tasarla → Rengini Değiştir → Tasarımı Kaydet → Tasarımlarım yolunu A50'de
izlemek; her görev öncesi bildirilen numaralı referansla ekranı karşılaştırmak.

**Başarı ölçütü:** Altı etkinlik erişilebilir; katalog filtresi gerçektir;
seçilen ürün bağımsız hareket eder; yalnız seçilen ürünün rengi değişir; vazgeç
tasarımı değiştirmez; geri al tek adımdır; kayıt kapat/aç sonrasında korunur.
Yerleşim, renk, düğme ve eksik işlev farkları `docs/arayuz-durumu.md` içinde
A50 ekran görüntüsüyle kaydedilir.

### 3 Aralık — bütçe/alan önerileri ve tasarım özeti

**Codex'in yapacağı:** Ekran 07'de doğrulanmış ürün ölçüsü, adet, fiyat, alan
ve bütçe girdilerinden açıklanabilir kural sonuçları üretmek; bilinmeyen değeri
sıfır saymamak. Öneriyi fark göstererek uygulatmak ve geri alınabilir yapmak.
Ekran 09'da adet × birim fiyat, kurulum/taşıma ayrımı, renk onayı ve değişmez
tasarım snapshot'ı oluşturmak.

**Kullanıcının yapacağı:** Ekran 07 `07_akilli_oneriler.png` üzerinde bilinen
bir sığmama ve bütçe aşımı senaryosu girmek, öneriyi inceleyip uygulamak;
ardından ekran 09 `09_tasarim_ozeti.png` toplamını ve ürün satırlarını katalog
verisiyle karşılaştırmak.

**Başarı ölçütü:** Kural gerekçesi görünür, eksik ölçü “kontrol edilemedi”
olarak gösterilir ve öneri geri alınabilir. Satır/toplam hesabı doğrulanmış
veriyle tutarlıdır; fotoğraftan fiyat veya ölçü uydurulmaz; özet editördeki aynı
tasarımı gösterir.

### 4–5 Aralık — AR yönü, rehber, süre ölçümü ve yaşam döngüsü

**Codex'in yapacağı:** Ekran 08'de mevcut görünür kompozisyonu koruyarak
aynalamayı düzeltmek; asimetrik yazı testiyle PNG/UV/mesh yönünü ayırmak.
Rehberi doğru durumda gösterip yerleştirmede gizlemek, sıfırlamada geri
getirmek. Oturum isteği, TRACKING, uygun plane, geçerli dokunuş, anchor ve
model ekleme olaylarını API'nin gerçekten sunduğu ölçüde ayrı adlandırmak;
ölçülemeyen çizim olayını ölçülmüş göstermemek. Çıkışta kamerayı bırakmak.

**Kullanıcının yapacağı:** Ekran 05 Evimde Gör → ekran 08
`08_evimde_gor.png`; üç yeni oturumda yüzey bul, yerleştir, telefonu yana/ileri
taşı, sıfırla ve yeniden yerleştir; editöre dönüp tasarımı ve normal Kamera
uygulamasını kontrol et.

**Başarı ölçütü:** Yazı ilk yerleştirmede normal okunur; pano kamerayı takip
etmez ve aynı mekân noktasında kalır; rehber/reset doğru çalışır; editör düzeni
korunur; çıkış sonrası kamera açılır. API `true` sonucu çizilmiş kare veya
görünürlük kanıtı sayılmaz; temsili ölçek açıkça belirtilir.

### 6–7 Aralık — katalog/talep aktarımı ve kalan ekranlar

**Codex'in yapacağı:** Sürümlü manifest, kimlikler, görseller, kaynak/lisans ve
snapshot içeren katalog ve talep paketlerini dışa/içe aktarmak; tekrarlı içe
alımda çoğaltmamak ve bozuk/eksik/uyumsuz paketi güvenli reddetmek. Ekran 11,
12 ve 16 ile kalan alt menü/boş/hata durumlarını tamamlamak. Paket paylaşımını
alıcı tarafından içe alınmış taleple karıştırmamak.

**Kullanıcının yapacağı:** Firma Kataloğu → Katalog Paketini Paylaş; müşteri
tarafında paketi içe alıp tasarım/özet oluştur; Talep Paketini Paylaş; firma
rolünde ekran 11 `11_talepler.png` üzerinden içe aktar. Ekran 12
`12_profil.png` üzerinde rolün yerel demo olduğunu kontrol et.

**Başarı ölçütü:** Paket ikinci kurulum/cihazda aynı ürün ve tasarım kimlikleri,
görseller ve hesaplarla açılır; tekrar içe alım kopya üretmez. İptal edilmiş
paylaşım “gönderildi”, içe aktarım stok rezervasyonu sayılmaz. Bozuk paket
mevcut kayıtları silmez.

### 8–12 Aralık — hata düzeltme, fiziksel kabul ve teslim

**Codex'in yapacağı:** İzin reddi, bağlantı kesintisi, boş/düşük kaliteli
analiz, bozuk dosya, eksik ürün, bilinmeyen fiyat/ölçü ve tekrar işlemlerini
test etmek; 17 ekranı referans ve A50 görüntüleriyle karşılaştırıp farkları
`docs/arayuz-durumu.md` içinde kapatmak. Analyze, unit/widget/entegrasyon
testleri ve uçtan uca fiziksel prova sonrasında sürüm, commit, APK kimliği/hash,
kurulum notu ve bilinen sınırlılıkları hazırlamak.

**Kullanıcının yapacağı:** Samsung A50'de temiz başlangıçtan rol → müşteri oda
fotoğrafı → SegFormer/YOLO analizi ve düzeltme → editör → renk/öneri → kayıt →
AR → özet/talep; organizatör fotoğrafı → insan onayı → katalog → paket aktarımı
akışlarını çalıştırmak. Her numaralı ekranda referansla yerleşim, renk, düğme
ve işlev farklarını bildirmek.

**Başarı ölçütü:** Zorunlu yöntemler gerçek girdide gerçek çıktı üretir ve
uygulamanın sonraki kararını etkiler; 17 ekranın çalışan rota ve hata durumları
vardır; üç yöntem yalnız rapor/yorum seviyesinde değildir. A50 uçtan uca kabul,
temiz kurulum ve yeniden açılış geçer. Bilinen sınırlılıklar saklanmaz. Ancak
bu kanıtlarla 12 Aralık hedefi tamamlandı olarak işaretlenir.

## 9. Kritik bağımlılıklar ve kapılar

- Kalıcı tasarım kodu ve 24 Kasım A50 kapat/aç, düzeni koruma ve kopyasız
  güncelleme kabulü tamamlandı. Altın pano editör kabulü ayrıca korunur.
- SegFormer checkpoint/sınıf haritası ile YOLO ağırlık/sınıf haritası, lisans,
  gerçek oda fotoğrafları ve ölçüm ortamı 25 Kasım başlamadan sabitlenmelidir.
- Telefonun analiz ortamına erişimi, mahremiyet, bağlantı kesintisi ve model
  yükleme maliyeti 26 Kasım ortam kararının parçasıdır. Mac `localhost` A50
  değildir.
- Organizatör kataloğu için izinli kaynak fotoğrafı ve kullanıcı tarafından
  doğrulanmış ürün adı, ölçü, fiyat, stok ve renk bilgisi gerekir; bunlar
  görüntüden uydurulamaz.
- Alan/bütçe önerileri gerçek ürün ölçü/fiyatı olmadan kabul edilemez. ARCore
  3B anchor ile SegFormer'ın 2B maskesi aynı veri değildir.
- Referans görseller tasarım hedefidir; uygulama ekranı değildir. Her ekran
  görevi başlamadan numara, ad, dosya ve uygulama yolu bildirilir; ilgili görsel
  açılır. Eksik görsel yerine başka tasarım kullanılmaz.
- Kesin teslim saati ve kullanıcının günlük/haftalık ayırabileceği süre hâlâ
  plan riski olarak açıktır. Tarih sapması zorunlu yöntemleri sabit sonuçlarla
  taklit etme veya kapsamdan sessizce çıkarma gerekçesi değildir.

## 10. İlk tek görev

24 Kasım kalıcı tasarım kaydı Samsung A50 fiziksel kabulü tamamlandı; tekrar
istenmeyecek. R01–R03 gerçek SegFormer + YOLO yerel deneyi ve yerel geliştirme
HTTP servisi doğrulandı. R01 ve R02 için 03 → 04 akışı ve üç katman kontrolü
A50'de kullanıcı tarafından doğrulandı. R01 ve R02 ile 04 → 05 geçişi, fotoğraf
arka planı ve dekor ekleme, taşıma ve boyutlandırma da doğrulandı.

## 11. 4 Aralık teslim uygulaması ve fiziksel kabul

| Aşama | Bu sürümdeki uygulama ve doğrulama |
|---|---|
| 1 · 10 | Mevcut kayıt biçimi okunuyor. Yeni sürüm ürün verisini, rengi, şeffaflığı, adedi, katman sırasını ve isteğe bağlı kapak görselini aynı tasarım kimliğinde saklıyor. Önceki A50 kabulü korunur. |
| 2 · 03–04 | R01 ve R02 yeniden gerçek SegFormer ve YOLO ile işlendi. HTTP 200, ayrı kimlikler, fotoğraf SHA-256 eşleşmesi, maske boyutu ve kutu sınırı doğrulandı. |
| 3 · 03–05 | Galeri ve kamera aynı analiz yoluna gider. Kutular düzeltilebilir. 2B örtüşme arttığında uyarı görünür, ayrılınca kalkar. Boş alan işareti kaldırıldı. R01’de yüzey sınırı, R02’de üst üste gelen parçalar nedeniyle yerel önizleme HTTP 422 ile durduruldu. Yerel eşya kaldırma kalitesi açık. |
| 4 · 13–16 | Fotoğraf, aday veya kutu ile SAM, insan onayı, ürün bilgisi, kalıcı katalog ve editör halkaları kodda. İzinli F03 örneğinde gerçek SAM HTTP çağrısı üç otomatik aday ve bir yönlendirilmiş saydam PNG verdi. |
| 5 · 01–02, 05–06, 10, 12 | İki rol, altı etkinlik, ürün kataloğu, seçili renk ve şeffaflık, geri alma, kayıt, arama ve yerel profil bağlı. |
| 6 · 07, 09 | Toplam bilinen birim fiyat × adetten hesaplanıyor. Kayıtlı ölçü ve kullanıcı alanı kural tabanında karşılaştırılır. Bilinmeyen ölçü açıklanır. Uygulanan öneri geri alınabilir, özet canlı düzeni gösterir. |
| 7 · 08 | ARCore yüzey anchor’ı, ilk kamera pozuna bakan pano, rehber, yeniden deneme, sıfırlama, 2B dönüşü ve Galeri’ye PNG kaydı kodda. İlk geçerli yüzey dokunuşu ile nesne kuyruğa kabul süresi farklı ölçümlerdir. Eklentinin ilk çizilen kare doğrulaması yoktur. Yazı yönü, yürürken sabitlik ve üç oturum A50 testi bekliyor. |
| 8 · 09, 11, 12, 16–17 | Android dosya paylaşımı ve paket seçimi bağlı. Yerel depoda aynı kimlikte ikinci kayıt oluşmuyor. İçe aktarılan kartlar gerçek ürünleri ve fiyatları kullanıyor. İki fiziksel cihazda paylaşım henüz denenmedi. |

### Yöntemlerin uygulandığı noktalar

- Derin öğrenme, SegFormer ve YOLO `experiments/room-analysis/room_analyzer.py`
  içinde, 03’ün yüklediği orijinal fotoğrafta çalışır. 04 maske ve kutuları
  aynı EXIF sonrası koordinata yerleştirir.
- Bilgisayarlı görü `lib/editor/room_placement_guide.dart` içinde ekran
  koordinatında örtüşmeyi hesaplar. `local_room_preview.py` koruma
  sınıfları, silüet, yüzey sınırı ve doku kanıtı yoksa önizlemeyi durdurur.
- SAM ViT-B `sam_parts.py` üzerinden 13–14’te otomatik nokta veya elle
  seçilmiş kutu ile çağrılır. SegFormer ve YOLO müşteri analizinde kalır.
- ARCore `lib/ar_experiment/evimde_gor_page.dart` içinde yerel kompozisyonu
  canlı görüntü yüzeyine sabitler. Pano görsel ölçekle sunulur.

### Otomatik kontrol

- `flutter analyze --no-pub` temiz. `flutter test --no-pub` 38 test geçti.
- Python servisinde 8 test geçti. Gerçek R01/R02 analizi ve F03 SAM aday
  çıkarımı ayrı çalıştırıldı. Ücretli sağlayıcı çağrısı yapılmadı.
- JDK 21 ile ARM64 Android debug derlemesi başarılı. APK
  `build/app/outputs/apk/debug/app-debug.apk` konumunda. Çok mimarili
  çevrimdışı derleme için x86_64 ve armeabi-v7a Flutter motoru önbelleği eksik.

### Mac ve A50 USB

Proje kökünde bir Terminal’de:

```sh
env -u GEMINI_API_KEY -u OPENAI_API_KEY HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 \
  experiments/room-analysis/.venv/bin/uvicorn service:app \
  --app-dir experiments/room-analysis --host 127.0.0.1 --port 8767
```

İkinci Terminal’de:

```sh
curl -fsS http://127.0.0.1:8767/health
ADB="$HOME/Library/Android/sdk/platform-tools/adb"
"$ADB" devices -l
"$ADB" reverse tcp:8767 tcp:8767
flutter run -d A50_CIHAZ_KIMLIGI --dart-define=ROOM_ANALYSIS_URL=http://127.0.0.1:8767
```

### Tek fiziksel kabul sırası

1. **01–02:** Müşteri rolünü seç, altı etkinliğin açıldığını ve 05’e gittiğini kontrol et.
2. **03–05:** Fotoğraf Çek ile yeni çekim aç. Sonucu Düzelt ile bir hatalı kutuyu çıkar ve aynı fotoğrafla tasarla. Dekoru eşya kutusu üzerinde taşı, sonra uzaklaştır. Eşyalar kapalıyken servis güvenilir sonuç vermezse orijinalle devam et. Önceki R01/R02 ve katman kabulünü tekrar etme.
3. **06, 10, 12:** Yalnız seçili ürünü renklendir, bir rengi iptal et ve birini uygula. Geri almayı ve renk/şeffaflık değerlerinin yeniden açılmasını kontrol et. Yerel profil düzenlemesini dene.
4. **13–16:** İzinli bir organizasyon fotoğrafından otomatik aday aç, bir parçayı elle yeniden yönlendir ve onayla. Ürünü kaydet ve müşteri editörüne ekle.
5. **07, 09:** Ürün fiyat ve ölçülerini kullanarak düşük bütçe veya dar alanı dene. Öneriyi uygula ve geri al. Gerçek toplamı ve özeti karşılaştır.
6. **08:** Üç ayrı kamera oturumu aç. Yazının yönünü, yana yürüyünce sabitliği, rehber, sıfırlama, süre kaydı ve Galeri’de PNG’yi kontrol et. Çıkınca kamera uygulamasını aç.
7. **09, 11, 16–17:** Talep ve katalog paketlerini karşı rolde ikişer kez içe aktar. Ürün, görsel, renk, adet ve fiyatın korunmasını ve kopya oluşmamasını kontrol et. Bir paylaşımı iptal et. Favoriyi ekle ve tekrar aç.

17 onaylı görsel açıldı ve 17 Samsung A50 görüntüsü referanslarıyla yan yana
kaydedildi. Ekran eşlemeleri ve görsel farklar [arayüz durumunda](arayuz-durumu.md)
yazılıdır. A50'de R02 için dört kutu, orijinal fotoğrafa dönüş ve tahtın
koltukla örtüşme uyarısı görüldü. F03 üç SAM adayı verdi ve ürün formu açıldı.
08'de canlı kamera ile yüzey arama görüldü. Sabitleme, düz yazı, yürüyüş,
üç oturum, Galeri kaydı ve cihazlar arası aktarım fiziksel kabul bekliyor.



## G09 — Yerel eşya kaldırma açık hatası

A50’de 04 — Mekân Analizi ekranında Duvar ve Zemin açık, Eşyalar kapalıyken **Bu Mekânla Tasarla** seçimi bazı fotoğraflarda eşyaların bulunduğu alanları krem renkle kaplanmış gibi gösteriyor veya eşyaları olduğu yerde bırakıyor. Son A50 servis kayıtlarında Salon ve Kına isteği HTTP 422, Düğün isteği HTTP 200 döndürdü. HTTP 200 görsel kalite kabulü sayılmaz. **Durum açık.** R02 Salon, R05 Kına ve R06 Düğün için birleşik dekor maskeleriyle çalıştırılan Big-LaMa, üç görüntüde de görsel kabulü geçemedi. Servis kalite onayı olmayan boş mekân görüntülerini yayınlamıyor. Kullanıcı orijinal fotoğrafla editöre devam edebilir. [G09 yerel deney raporu](../experiments/room-analysis/G09_LAMA_REPORT.md)
