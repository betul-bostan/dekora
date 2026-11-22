# DEKORA — ürün hedefi ve üç haftalık teslim planı

Güncelleme: 22 Kasım 2026. Teslim kapıları: 28 Kasım, 5 Aralık, 12 Aralık 2026. 12 Aralık şimdilik iç teslim hedefidir; kesin teslim saati ve haftalık çalışma süresi henüz belirtilmedi.
Bu belge hedefi tanımlar; uygulanmış özellik listesi değildir.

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
fiziksel kayıt kabulü henüz bekleniyor. Aşağıdaki başlangıç envanterinde yerel
tasarım kaydını “yok” gösteren ifadeler bu aşamadan önceki durumu anlatır;
diğer planlanmış kayıt/aktarım işlevleri henüz uygulanmadı.

## 1. Gerçek başlangıç ve çalışma sınırı

- Proje: dekora
- İncelenen dal: feature/evimde-gor-v1
- Başlangıç commit'i: cff3d94 — Restore visible AR panel baseline for physical comparison.
- İnceleme başında kaydedilmemiş değişiklik yoktu. Bugünkü kapsam yalnızca bu belgedir.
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
| Katmanlı editör | Perde, LED, taht; seçim, taşıma, oranlı görsel ölçek, sil, temizle, geri al | Bağımsız ürün, sıralama, tek adımlı sürükleme geri alma, küçük ekran, ölçek/konum | Editörden AR'ye kompozisyon aktarımı son testte görüldü; tüm editör kabul listesi için ayrı cihaz kaydı yok | Gerçek katalog, etkinlik filtresi, fiyat, kalıcı kayıt |
| Şeffaf kompozisyon | Oda/çerçevesiz PNG ve glTF pano | ExportMode yapısı/katman sırası; tam cihaz PNG yönü testi değil | cff3d94 testinde dekor tekrar göründü | Aynalı yazı; üretim PNG'sinin fiziksel yön tanısı |
| AR | İzin/destek kontrolü, yatay plane hit, anchor, pano, sıfırlama, çıkış kodu | Geometri/dönüş yardımcıları ve rota sonrası editör geçmişi; gerçek tracking değil | Kısa anchor testi ve son görünür kompozisyon | Aynalama, uzun kayma, doğru native olay süreleri, rehberin otomatik kapanması, reset ve çıkış sonrası kamera kabulü |
| Fotoğraf → katalog | Yok | Yok | Yok | Fotoğraf seçimi, tespit, maske, onay, ürün formu, katalog depolama |
| Renk / fiziksel ölçü / öneriler | Yalnız görsel ölçek var | Görsel ölçek testi var | Renk/ölçü önerisi kanıtı yok | Maske ile renk, cm verisi, geometrik kurallar, bütçe önerileri |
| Özet / firma talebi / kalıcı tasarım | Yok | Yok | Yok | Fiyat satırları, kayıt, paylaşım/import, talep takibi, firma cihazına ulaşma |
| İkincil ekranlar | Yok | Yok | Yok | Tasarımlarım, Talepler, Profil, favori, ilham, görünüm kaydetme |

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
| Tasarımlarım | id/ad/tarih/kapak; kaydet, yeniden aç, yeniden adlandır, sil (onay/geri alma) | Henüz yapılmadı; controller yalnız RAM | Uygulama kapat/aç sonrası düzen aynı |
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

Kaynak incelemesi: backend, API istemcisi, kullanıcı hesabı, katalog repository'si, paylaşım/import veya veritabanı yok. Kalıcı yerel tasarım kaydı bile yoktur. Yalnız editör RAM durumu ve AR için cache/dekora_ar_panel altında geçici composition.png/glTF vardır. Bu cache katalog veya Tasarımlarım değildir. Organizatörün ürünü müşteriye ve müşteri talebi firmaya bugün ulaşmaz.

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

## 8. İlk uygulanacak tek teknik iş

**İş:** birkaç gerçek fotoğrafta “parçayı bul → görünür bölgesini ayır → insan onayı → şeffaf PNG'yi mevcut editörde bağımsız göster” dikey deneyi. Dokuz ekranın tamamını kurmadan bu belirsizlik giderilecek.

Yöntem önerisi (seçim henüz yapılmadı):
1. Test girdilerini ve hedef nesneleri iş başlamadan sabitle. Geliştirici referans kutularını ve görünür-bölge maskelerini hazırlayıp model çıktısından bağımsız saklar. Kullanıcıdan teknik maske çizmesi beklenmez; hedef ürünleri ve referans/çıktıların görsel doğruluğunu onaylar. Hazırlık tablosu ve iş bölümü experiments/photo-extraction/README.md dosyasındadır.
2. Otomatik aday kutusu/kategori için hazır açık kelime dağarcıklı detektör; tıklama/kutu ile yönlendirilen hazır segmentasyon modeliyle maske çıkarımı araştır. Manuel kutu+tıklama tabanını da aynı veride çalıştır. Tespit ve maske doğruluğunu ayrı ölç.
3. Sonuçları organizatör düzeltsin/onaylasın; örtülü kısımlar üretilmeden eksiklik notu gösterilsin. Çok ince LED parıltısında maske/alpha kalitesini ayrı değerlendir.
4. RGBA PNG ve kaynak maskeyi sakla; bağımsız geçici ürün kimliğiyle editörde katman olarak göster; ekle/taşı/sil diğer parçaları değiştirmesin. Araç çıktısını hazır firma kataloğu diye sunma.
5. İlk deney geliştirici Mac'inde çevrimdışı/yerel modelle yapılabilir; mobil çalışma maliyeti ölçülmeden A50'de çıkarım sözü verilmez. Teslim APK'sında fotoğraf işlemenin nerede çalışacağı ayrıca kararlaştırılmalı.

Eksikler: kesin model/sürüm, ağırlık ve kod lisansı, Apple Silicon kaynak gereksinimi, veri aktarımı/mahremiyet, gecikme ve API maliyeti bugün seçilmedi; yeni paket/model kullanmadan resmi belgelerle doğrulanacak. Gerçek fotoğraflar ve referans maskeler yok; mevcut üç ekran görseli test seti yerine kullanılamaz. Mobil entegrasyon yöntemi ve süre bütçesi belirsiz.

Önerilen kabul eşiği (deneyden önce onaylanacak, mevcut başarı iddiası değil):
- En az 3 fotoğraf × 3 hedef = 9 görünür nesne; her biri için kutu bulunma ve kategori doğruluğu ayrı.
- Otomatik kutu hedeflerinin en az 7/9'u IoU≥0,5; başarısızlar ve elle ekleme süresi raporlanır. Manuel kutu tabanı “otomatik tespit” sayılmaz.
- Maske görünür bölgede hedef ortalama IoU≥0,85; LED/ince yapı ve kenar kalitesi ayrıca insan incelemesiyle raporlanır, ortalama kötü örneği gizlemez.
- Onay sonrası en az 6/9 parça bağımsız editör katmanı olarak kullanılabilir; yanlış ürün kabulü yok. Kalanlarda neden/manuel düzeltme maliyeti yazılır.
- Her parça için otomatik işlem süresi, insan düzeltme süresi ve tepe bellek kaydedilir; temiz/detaylı/örtüşen örnekler ayrı listelenir. Aynı donanımda manuel arka plan ayırma tabanıyla karşılaştırılır.
- A50'de onaylı üç PNG aynı tasarımda; alfa kenarları krem ve koyu fonda kontrol; silme/geri alma/ölçek testleri ve kayıp kaynak yolu kontrolü. Deneyin asıl çıkışı ölçüm tablosu+başarılı/başarısız cutout'lardır.

**Karar 3 — 24 Kasım deneyinden sonra:** onaylı yerel model/insan düzeltmeli akışın mı, uzaktan servisli çıkarımın mı teslim edileceği. Öneri: önce yerel geliştirici deneyi, sonuçlarla mobil/onay arayüzüne geçiş. Servis seçimi varsa erişim/maliyet/anahtar saklama kararı gerekir. Deney başarısızsa otomatik tespit başarılmış gösterilmez; insan yönlendirmeli kapsam açıkça onaylanır ve takvim yeniden değerlendirilir.

## 9. Üç teslim kapısı ve çalışma sırası

Tarihler hedef ve kapsam kapısıdır; 12 Aralık iç teslim hedefidir. Kesin teslim saati ve haftalık çalışma süresi henüz belirtilmedi. Planın fizibilitesi bu bilgilerle güncellenecek; tamamlandı işaretlemek için kanıt gerekir.

### Kapı 1 — 28 Kasım 2026: fotoğraf → onay → katalog → editör
- 22–24 Kasım: ilk dikey deney, gerçek veri/haklar, model/aktar kararları ve veri sözleşmesi.
- 25–27 Kasım: ekran 1–3 en küçük çalışan akış; kalıcı ürün/variant; mevcut editörün gerçek PNG ürünü göstermesi; hata/iptal/onay.
- 28 Kasım kabul: en az iki farklı gerçek fotoğraftan onaylı ürünler; kaynak ve ölçüm raporu; yeniden başlatmada katalog kalır; yalnız onaylanan ürün müşterinin editöründe bağımsız görünür. Aktarım seçildiyse paket bir cihazdan ötekine içe alınır.
- Kanıt: test raporu, varlık manifest'i, A50 kısa kayıt, commit/APK kimliği. Yalnız hazırlanmış demo PNG gösterimi fotoğraf çıkarımı kabulü değildir.
- Kapı geçmezse ikinci hafta görsel ciladan önce bu bağımlılık çözülür.

### Kapı 2 — 5 Aralık 2026: katalog → tasarım → AR → firma çıktısı
- 29 Kasım–1 Aralık: etkinlik/katalog, ürün varyantı, renk taslağı, fiziksel ölçü/fiyat ayrımı; kalıcı Design/DesignItem ve Tasarımlarım.
- 2–3 Aralık: sınırlı ve gerekçeli alan/bütçe kuralları, özet ve firma paketi/paylaşım; Talepler/Profil temel kayıtları.
- 4–5 Aralık: çalışan görünürlüğü koruyan ayrı AR yön düzeltmesi; gerçek native olaylarla ölçüm, hatalı etiketlerin kaldırılması; rehber/reset/oturum çıkışı. Fotoğraf çıkışı ve görünümü kaydet.
- Kabul: kataloğa alınan ürünlerle müşteri tasarımı kaydedilip açılır; yalnız seçili ürün renk/görsel ölçek değişir; aynı kompozisyon AR'de normal yazıyla görünür ve anchor'a bağlı kalır; reset ve çıkış/Kamera testi geçer. Firma çıktısında ürün/variant/adet/birim bedel/toplam/renk onayı/gerçek cm/görsel ölçek ayrımı korunur.
- Aktarım kararına göre ikinci cihazda firma çıktısı açılır/içe alınır. Yerel demo ile canlı firma teslimi ayrılır. AR fiziksel kabul geçmeden tamamlandı denmez.
- Kanıt: otomatik testler + aynı ortamda tekrarlı AR ölçümleri (ilk görüntü/plane/model ayrı, ölçülemeyen açık) + iki cihaz teslim kaydı. Önce/sonra karşılaştırma olmadan “hızlandı” denmez.

### Kapı 3 — 12 Aralık 2026: temiz kurulumla uçtan uca teslim APK'sı
- 6–8 Aralık: eksik/boş/izin reddi, hatalı dosya, stok/renk belirsizliği, fiyat ve talep tekrarları; ikincil eylemler; A50 klavye/kaydırma/geri testleri.
- 9–10 Aralık: temiz kurulumdan veri sağlama/import; ayrı cihazlar arası baştan sona prova; profil/rol ve kayıt kalıcılığı. Temiz kurulum ayrı test olarak kullanıcı verisi yedeklenerek yapılır, izinsiz veri silinmez.
- 11–12 Aralık: flutter analyze, ilgili unit/widget ve entegrasyon testleri; A50 fiziksel kabul; sürüm numaralı release APK/hash/commit, kısa kurulum-kullanım notu ve bilinen sınırlılıklar.
- Kabul senaryosu: temiz başlangıç → fotoğraf → düzelt/onay → ürün bilgisi → katalog → aktar/import → etkinlik → bağımsız tasarım → renk/boyut → kurallı kontrol → 2D/AR → görünüm/özeti kaydet → firma çıktısı → alıcıda aç/import → uygulamayı yeniden aç.
- Desteksiz cihazda 2D editör kalır, AR gereksinimi açıklanır. A50 destekli AR fiziksel kabul ayrıca gerekir.
- Görsellerin sayı/fiyatları, sahte AI sonucu veya yarım düğmeler kabul yerine geçmez. Ders karar modülü ve bitirme modüllerinin girdi/yöntem/çıktı/değerlendirmesi ayrı anlatılır; hoca onayı henüz kesin değildir.

## 10. Hemen sonraki adım ve takvim girdileri

İlk teknik iş yalnız 8. bölümdeki gerçek fotoğraf dikey deneyidir. Önce veri seti ve ölçüm formu, sonra model seçimi, ardından cutout'u mevcut editöre bağlama; dokuz ekranı bir kerede kodlama yok.

Takvimde açık bilgi: gerçek teslim tarihi/saati ve haftalık ayırılabilecek çalışma süresi henüz belirtilmedi; 12 Aralık yalnız iç hedeftir. Tasarım tercihi, hedef ürünlerin/görsel sonuçların onayı, gerçek katalog verisi ve fiziksel cihaz kontrolleri kullanıcıda; referans kutu/maske hazırlığı, kod/test/kanıt kaydı geliştirici işidir. Üç haftanın kalan kapsamı kapasite bilgisi geldiğinde yeniden tahmin edilmelidir.

