# G06–G07 · YOLO ve ortak SAM kesiti

## Akış ve kurallar

- `room_analyzer.py` → `RoomAnalyzer.analyze_bytes`. Aynı COCO YOLO11n ağırlığı (`yolo11n.pt`, Ultralytics 8.3.235) ve 768 piksel model girişi kullanılıyor. Ön eşik 0,18. Sınıf eşiği sandalye 0,18, koltuk ve yemek masası 0,20, saksı bitkisi 0,24. G05 SegFormer checkpoint’i, duvar/zemin izdüşümü ve eşyaya komşu sınır işlemi korunuyor.
- **Sınıf sınırları**: Berjer için ayrı COCO etiketi yok; model uygun görürse sandalye ya da koltuk döndürür. Yemek masası sınıfı sehpayı bazen kapsayabilir. Perde ve çiçek için mevcut metin istemli YOLOE profili ayrı çalışır. Taht, çiçek kemeri, avize ve özel dekor türleri açık tespit sınıfları arasında bulunmaz. Otomatik tespit olmadığında manuel seçim kullanılabilir.
- `sam_parts.py` → `_automatic`, `_guided`, `extract_parts`. SAM ViT-B (`facebook/sam-vit-base`, revizyon `70c1a07f894ebb5b307fd9eaaee97b9dfc16068f`) EXIF sonrası 1600 piksele kadar ölçeklenmiş kaynak fotoğrafı kullanır. Otomatik modda YOLO/YOLOE kutusu ile SAM maskesi arasında yeterli örtüşme varsa model etiketi korunur. Organizatör YOLO11n sandalye/masa eşiği 0,24, saksı bitkisi 0,28, koltuk 0,40. YOLOE eşiği perde 0,18, çiçek aranjmanı 0,30, çiçek alt istemleri 0,36–0,40. Elle seçimde en az 0,65 SAM skoru ve rehber içinde en az yüzde 60 maske kapsaması aranır. Birden fazla kutunun görünür pikselleri tek PNG’de birleşir. Kutuların dışı şeffaf kalır. Bir kutuda uygun maske bulunamazsa işlem eksik parçayı kendiliğinden eklemez ve kullanıcı alanı yeniden çizebilir. Elle seçilen parçaya otomatik isim atanmaz.
- `service.py` → `sam_extract_parts` ve `room_analysis_client.dart` → `extractPhotoParts`: 04 ve 14 aynı yerel `/extract-parts` endpoint’ini kullanır. 04’te **Sonucu Düzelt → Parça Ekle**, mevcut yanlış kutuların ve otomatik perde işaretinin kaldırılmasını da korur. Kesit 05’in **Diğer** kategorisinde seçilip taşınabilir. 14’te **Düzenle / Parça Ekle → Alan Ekle → SAM ile Kesiti Bul** bir kesitin yan ve alt parçalarını birlikte isteyebilir. Elle düzeltilen aday yeniden insan onayı bekler.
- `design_store.dart`: Kullanılan müşteri kesiti ayrı bir anonim kimlik ve PNG olarak tasarımla kaydedilir. Katman konumu, ölçeği ve şeffaflığı mevcut kayıt modelinden gelir. Katalog ürünleri, renk dönüşümü, inpainting ve eski kayıt biçimi korunur.

## Karşılaştırma girdileri

A50’deki salon dosyası yerel R02 ile SHA-256 üzerinden eşleşti. Kına için yerel R06 çapraz tül analiz girdisi, düğün için yerel ışıklı çiçek kemeri örneği kullanıldı. Kına ve düğün dosyalarının kullanıcının A50 denemesindeki fotoğraflarla birebir aynı olduğu doğrulanamadı. Her örneğin önce ve sonra sunucu girdileri kendi içinde birebir aynıdır. Fotoğraflar ve maskeli çıktılar Git dışında tutulur.

## Oda sonuçları

| Örnek | Oda YOLO sonucu önce → sonra | YOLO sn | SegFormer sn |
|---|---|---:|---:|
| Salon R02 | Koltuk, iki sandalye ve masa → aynı kutular ile 0,67 güvenli bitki kutusu | 1,87 → 2,38 | 2,97 → 3,18 |
| Kına R06 | Koltuk 0,86 → koltuk 0,86 | 0,62 → 0,83 | 1,46 → 1,84 |
| Işıklı çiçek kemeri | Kutu yok → kutu yok | 0,64 → 0,60 | 1,38 → 1,66 |

Tablo Mac CPU üzerindeki çıkarım ve son işlem sürelerini gösterir. Üç örnekte maske boyutları ve kutu sınırları geçerli. Duvar ve zemin piksel adetleri önceyle aynı kaldı. Salonda yeni bitki kutusu vazodaki dalları kapsıyor; `potted plant` genel model etiketidir. Berjer için ayrı bir tespit yok. Salon ve ışıklı kemer örneğinde oda YOLOE perde döndürmedi. R06’da önce ve sonra otomatik perde adayı vardı, ancak tam tül sınırı için manuel kesit kullanıldı. Kına örneğinde masa veya taht ayrı kutulanmadı. Işıklı kemerde general oda YOLO, koltuğu da atladı; organizatör akışında YOLOE/SAM koltuk adayı döndürdü.

## SAM kesitleri

- Kına tülünde üç kutu 44,31 sn’de adsız tek PNG üretti. Çapraz kumaş ve soldaki/sağdaki görünür alt parçalar kesitte yer aldı. Koltuğun kapattığı bölge tamamlanmadı.
- Kına çiçeğinde geniş tek kutu 46,98 sn’de çiçek ve yapraklarla standı kapsadı; stand aralığında aydınlık arka plan bulaşması görüldü.
- İlk düğün organizatör denemesi 38,63 sn’de koltuk (YOLOE 0,85), yanlış sandalye (0,36) ve üç adsız kesit döndürdü. Sandalye kutusu bir dekor iskeletiydi. Bu bulgu üzerine yalnız organizatör YOLOE sandalye kabul eşiği 0,46 yapıldı. Oda YOLO sandalye eşiği aynı kaldı.
- Çiçek için beş daha dar kutu 31,75 sn’de tek adsız PNG üretti. Çiçek ve yapraklar korundu, standın aralıklarındaki bulaşma azaldı. Sağ stand dikmesinde arka plan şeridi, üst çiçeğin çevresinde yer yer açık saçak kaldı.
- Son düğün organizatör denemesi 37,27 sn sürdü. Koltuk (0,85) ve dört adsız aday döndü. Süs iskeletine sandalye etiketi verilmedi. Bütün çiçek kemeri ve aydınlatma hâlâ ayrı otomatik ürün olarak çıkmadı. Bazı adsız adaylar arka plan parçalarını içeriyor; bunlar kullanıcı onayı gerektiriyor.

Yeni debug APK bir defa derlendi ve A50’de açıldı. Son servis `127.0.0.1:8767` üzerinde açık, USB yönlendirmesinde A50 `/health` isteği HTTP 200 döndürdü. Hedefli Flutter testi adsız kesitin seçimini ve kalıcı kayıt dönüşünü doğruladı. Üç fotoğrafın analiz ve kesit çıktıları gerçek yerel servis üzerinden alındı.

## Açık kelime dağarcıklı tespit değerlendirmesi

Önceki tablodaki R06 analiz JPEG'i ve ışıklı kemer örneği tarihsel deneme girdileri. Bu karşılaştırma için A50'deki Salon dosyasının SHA-256 değeri eşleştirildi. Kullanıcı Kına ve Düğün için A50'de kullandığı özgün dosyaları sağladı.

| Örnek | Dosya | SHA-256 |
|---|---|---|
| Salon | `raw/R02.jpg` | `e41b2ed7e12f3022e01c3808c372d2c0a6b0acccc3b2362187f2b70904bac175` |
| Kına | `test-images/R05_Kina.png` | `8c3d1ca3cebd16890e88cbe09070a9bcdd185eb4c273e0f5f2c5a2838c530040` |
| Düğün | `test-images/R06_Dugun.png` | `dc971dcedb64cbd80d6eff7da11de89d86524d1c03a1f9f8cd8cfed74396b66a` |

| Seçenek | Yerel durum | Boyut ve çıkarım maliyeti |
|---|---|---|
| YOLO11n | Mevcut COCO tabanı, Ultralytics 8.3.235 | Ağırlık 5,35 MiB. R02'de önceki Mac CPU çıkarımı ve son işlemi 2,38 sn. |
| YOLOE 11s Seg | Yerel ağırlık ve MobileCLIP metin kodlayıcısı hazır. Metin istemleri dekor sınıflarını genişletebilir. | Tespit ve segmentasyon ağırlığı yaklaşık 27 MiB. Genişletilmiş metin profili ayrı hazırlanabilir. |
| YOLO-World S v2 | Ultralytics 8.3.235 içinde yükleyici mevcut. Yeni metin sınıflarını hazırlayan uygulama yolu CLIP ViT-B/32 kullanıyor. | Resmî sürümde `yolov8s-worldv2.pt` 25.923.032 bayt, yaklaşık 24,7 MiB. S modeli için yayımlanan 640 piksel maliyeti yaklaşık 12,7 milyon parametre ve 51 GFLOP. CLIP ve SAM bu değerlere dahil değil. Apple Silicon üzerinde yerel ARM64 CPU ile ölçüldü. |

YOLO-World'ün araştırma deposu GPL-3.0 lisanslı. Burada değerlendirilen Ultralytics uygulaması ve resmî ağırlıkları için Ultralytics AGPL-3.0 ve Enterprise koşullarını yayımlıyor. Dağıtım değerlendirmesinde kullanılan ağırlığın ve metin kodlayıcısının koşulları da ayrı ele alınmalı. [YOLO-World araştırma deposu lisansı](https://github.com/AILab-CVC/YOLO-World/blob/master/LICENSE) · [Ultralytics lisans koşulları](https://www.ultralytics.com/license) · [YOLO-World model belgeleri](https://docs.ultralytics.com/models/yolo-world/) · [Resmî ağırlık sürümü](https://github.com/ultralytics/assets/releases/tag/v8.3.0) · [Model ölçüleri](https://github.com/ultralytics/ultralytics/blob/main/docs/model_data.py) · [YOLOE belgeleri](https://docs.ultralytics.com/models/yoloe/)

Tarihsel tablodaki ölçümler mevcut x86_64 servis ortamına ait. Yeni karşılaştırma aynı Mac’te ayrı ARM64 Python 3.11.14 ortamında, PyTorch 2.7.1, Ultralytics 8.3.235 ve CPU kullanılarak yapıldı. YOLO-World ve CLIP yerel ARM64 CPU’da birlikte çalıştı. MPS çıkarımı ölçülmedi. [Apple PyTorch Metal desteği](https://developer.apple.com/metal/pytorch/)

### Üç özgün fotoğrafta ölçüm

Bütün tespitler EXIF dönüşümü uygulanmış, en uzun kenarı en fazla 1600 piksel olan aynı görselden üretildi. Temel adaylar mevcut `sam_parts.py` sınıf eşiklerinden geçti. YOLO-World ve geniş YOLOE profili için güven eşiği 0,30, sınıflar arası NMS örtüşme eşiği 0,55. Model girişleri sırasıyla 640 ve 1024 piksel. İstemlerin tam listesi `decor_analysis.py` içinde. YOLO-World karşılaştırmasında aynı liste, `cross draped fabric` yerine `draped fabric` ve `LED sign` yerine `neon sign` ifadeleriyle kullanıldı.

| Fotoğraf | Mevcut YOLO11n + YOLOE | YOLO-World S v2 | Geniş YOLOE profili |
|---|---|---|---|
| Salon | Koltuk, iki başlıca sandalye, yemek masası ve vazo kutuları. Sandalye ve masa tekrarı, vazoya farklı etiketler. Perde, sarkıt ve iki sehpa eksik. | İki doğru sehpa kutusu, yemek masası ve sandalyeler. Normal koltuğa yanlış `ornate loveseat` etiketi ve tekrarlanan küçük kutu. Vazoyu saksı bitkisi saydı. İki sehpa SAM kabulünden geçmedi. | İki ayrı sehpa doğru ve her biri SAM kabulünden geçti. Koltuk ve sandalyeler görüldü. Vazo etiketi ile sandalye tekrarı bu profilin canlıya alınmayan sonuçları. Perde ve sarkıt eksik. |
| Kına | Taht koltuk olarak bulundu. Sağ ve sol çiçekler ayrı aday verildi. Çapraz tül, sehpa, avize ve fenerler eksik. | Dekoratif koltuğun tam kutusu ve sehpa doğru. Sehpa SAM kabulünden geçti. Tül, avize, çiçek standları ve fenerler eksik. | Sehpa ve avize doğru, ikisi de SAM kabulünden geçti. Dekoratif koltuk kutusu doğru. Tül ve fenerler eksik. |
| Düğün | Koltuk ve iki oturma nesnesi doğru. Çiçek kemeri genel aranjman olarak çıktı, sağ standda parçalı ve örtüşen kutular var. Beyaz perde, sehpa ve avize eksik. | Sehpa, avize, koltuk ve iki sandalye kutusu doğru. Avize ve sehpa SAM kabulünden geçmedi. Çiçek kemeri, standlar ve perde eksik. | Sehpa ve avize doğru, ikisi de SAM kabulünden geçti. Koltuk ve iki sandalye de doğru. Perde, çiçek kemeri ve standlar bu ek profilde çıkmadı. |

| Fotoğraf | Temel tespit sn | YOLO-World sn | Geniş YOLOE sn | Temel / YOLO-World ek / geniş YOLOE SAM sn |
|---|---:|---:|---:|---:|
| Salon | 1,30 | 0,27 | 1,55 | 12,62 / 1,02 / 15,57 |
| Kına | 1,70 | 0,40 | 1,03 | 19,83 / 0,66 / 22,77 |
| Düğün | 2,13 | 1,17 | 1,23 | 23,48 / 0,93 / 11,52 |

YOLO-World SAM süresi aynı fotoğrafın önceden hesaplanmış görüntü kodlamasını kullanan ek maske çözüm süresi. Diğer iki SAM sütununda görüntü kodlama dahil. Bunlar tek çalıştırmadaki Mac ölçümleri. Model hazırlığı ayrı ölçüldü: mevcut tespit modelleri 0,54 sn, YOLO-World ve sözlüğü 11,79 sn, SAM 0,19 sn. YOLO-World ağırlığı SHA-256 `9b2c17ab6124a913e9b3a5c170617920d91b0f01111a8479da69f00e2cf27792`. CLIP ViT-B/32 ağırlığı SHA-256 `40d365715913c9da98579312b702a82c18be219cc2a73407c4526f58eba950af`. Deneydeki Ultralytics CLIP uyarlaması AGPL-3.0, OpenAI CLIP proje deposu MIT lisansı yayımlıyor. [Ultralytics CLIP lisansı](https://github.com/ultralytics/CLIP/blob/main/LICENSE) · [OpenAI CLIP lisansı](https://github.com/openai/CLIP/blob/main/LICENSE)

Karşılaştırmada geniş YOLOE, yeni altı nesneyi (dört sehpa, iki avize) SAM kesitiyle destekledi. YOLO-World, yeni nesnelerden Kına sehpasını SAM ile destekledi ve Salon koltuğunu yüksek güvenle yanlış adlandırdı. Bu nedenle canlı serviste mevcut YOLOE ağırlığı için yalnız sehpa ve avize çıktıları eklendi. Perde ve çiçek akışları mevcut modellerde kalıyor. Balon, balon kemeri, özel pano ve LED yazısı bu üç görüntüde doğrulanmadı. Fotoğraflarda görünen ince ayak, kristal ve stand boşluklarında yer yer eksik piksel veya arka plan bulaşması var. Üç örnekten genel doğruluk oranı çıkarılmadı.

### Canlı uygulama noktaları

- `decor_analysis.py` → `DecorAnalyzer.detect`: Yerel, önceden hazırlanmış profil ve mevcut YOLOE ağırlığı ek adayları çıkarır. Kutu koordinatları kaynak fotoğrafa geri ölçeklenir.
- `room_analyzer.py` → `RoomAnalyzer.analyze_bytes`: Ek kutular, SegFormer duvar ve zemin maskeleri hesaplandıktan sonra eklenir. 04 mevcut katmanda Türkçe Sehpa ve Avize adlarını gösterir.
- `sam_parts.py` → `_automatic`: Temel YOLO/SAM adayları korunur. Ek adaylar aynı görüntü kodlaması ve mevcut maske doğrulamasıyla işlenir, örtüşen kesitler elenir. 04 ve 14 mevcut `/extract-parts` yolunu kullanır. Elle seçim de aynı serviste çalışır.
- Fotoğraflar, sayısal sonuçlar ve karşılaştırma görselleri Git dışında. Yerel sonuç klasörü `output/g06-g07-open-vocabulary/`.

### Servis ve A50 doğrulaması

Mevcut servis ortamında üç özgün fotoğraf hem `/analyze-room` hem `/extract-parts` üzerinden HTTP 200 döndürdü. Üçünde kaynak hash’i, kutu ve maske boyutları doğrulandı. Yeni SAM adaylarında fotoğrafa bağlı kimlik, normalleştirilmiş kutu ve gerçek PNG şeffaflığı kontrol edildi. Salon R02’nin duvar ve zemin PNG dosyaları önceki çalıştırmayla bayt düzeyinde eşleşti.

| Fotoğraf | Doğrulanan ek kutu ve kesit | Oda analizi sn | Ek YOLOE sn | Otomatik SAM isteği sn |
|---|---|---:|---:|---:|
| Salon | 2 sehpa | 48,41 | 8,85 | 86,23 |
| Kına | 1 sehpa, 1 avize | 10,18 | 3,89 | 51,57 |
| Düğün | 1 sehpa, 1 avize | 10,47 | 3,78 | 56,27 |

Bu satırlar Rosetta CPU üzerinde tek HTTP isteklerine ait. İlk Salon ölçümü Android derlemesiyle aynı zamana denk geldi. Debug APK bir kez derlendi ve A50’de ön planda açıldı. A50’den USB yönlendirmesiyle 8767 sağlık isteği HTTP 200 döndürdü. Üç görselin model ve kesit doğrulaması servis üzerinden yapıldı. Telefon ekranında görsel kabul bekliyor.

## G06–G08 · A50 geri bildirimi sonrası

Aynı üç özgün fotoğraf 8767’deki güncellenen servise gönderildi. Mevcut YOLO11n ve YOLOE ağırlıkları kullanıldı. Sehpa ve avize profili korundu. Ek dekor istemleri mevcut yerel metin kodlayıcısıyla hesaplandı. Üç fotoğrafın duvar ve zemin PNG dosyaları önceki servis çıktılarıyla bayt düzeyinde eşleşti.

| Fotoğraf | Güncel doğrulama |
|---|---|
| Salon R02 | Önceki ve güncel yerel çalıştırmada otomatik perde çıkmadı. A50’deki TV→perde davranışı bu çalıştırmada tekrarlanmadı. TV olduğu doğrulanan COCO kutusu veya SegFormer sınıfıyla güçlü örtüşen perde adayı artık eleniyor. TV ve TV ünitesi tam görüntüde veya dört örtüşen model kırpımında güvenilir kutu üretmedi. Kırpımlı arama servise alınmadı. |
| Kına R05 | İki ayrı yan çiçek aranjmanı kutusu geldi (0,51 ve 0,35). Avize korundu (0,54). Stand altındaki fenerler ve ışıklar güvenilir sonuç vermedi. |
| Düğün R06 | Sol ve sağ aranjmanlara ayrı kutular geldi (0,42 ve 0,49). Aynı aranjmanın içindeki güçlü biçimde örtüşen çiçek kutuları elendi. COCO’nun iki genel bitki kutusu önceki çalıştırmada da vardı. |

Müşteri ve organizatör `GuidedCutoutDialog` ile aynı kutu seçim ve önizleme akışını kullanıyor. 360 × 740 Flutter testi, 04’te **Sonucu Düzelt → Parça Ekle** ile pencerenin açıldığını ve iki alan çizilince SAM düğmesinin etkinleştiğini doğruladı. Kına fotoğrafında iki alanlı gerçek perde isteği 56,16 sn’de tek 600 × 214 RGBA kesit döndürdü. Çiçek silüetleri ile iki görünür alan arasındaki boşluklarda alfa sıfır. İnce kenarlarda küçük kumaş parçaları eksik. SAM yalnız görünür kaynak piksellerini kullanıyor.

05–06’da müşteri kesitlerinin alfa kanalı mevcut bölgesel renk gölgelendiricisinin maskesi. Uygulama kaynak luminansı ve şeffaflığı kullanır. 16’da kayıtlı etkinlik ve dekor kategorisi alanlarıyla ayrı gruplar gösterilir. Ürün paketinin ve kayıtların veri biçimi aynı kalır.

## G06–G08 · A50 kaynaklarıyla kesit aktarımı ve renk kaydı

A50’nin son isteklerindeki üç kaynak SHA-256 değeri uygulama önbelleğindeki dosyalarla birebir eşleşti. Aynı dosyalarda Salon TV kutusu 0,31 güvenle vardı. Eski 0,35 koruma eşiği, onunla yüksek oranda örtüşen 0,062 güvenli perdeyi elememişti. Koruma, COCO TV kabul eşiğiyle birleştirildi. Yeni cevap bir perde adayı eledi, TV ve TV ünitesi kutularını korudu. Kına’da tek yan çiçek adayı görüldüğünde aynı YOLOE ve aynı güven eşiğiyle karşı yarı tarandı. Sağ 0,32 ve sol 0,38 aranjmanları ayrı geldi. Düğün’ün kutu dizisi ve üç fotoğrafın duvar/zemin PNG’leri önceki A50 hizmet çıktısıyla birebir eşleşti. Mac’te bu üç analiz sırasıyla 13,24, 10,83 ve 9,55 saniye sürdü.

04 onaylı kesiti daha önce yalnız editörün **Diğer** listesine ekliyordu. Yeni akış, yönü düzeltilmiş fotoğrafa ait onaylı kesiti kendi normalleştirilmiş sınırında yerleştirir ve seçer. SAM isteği analiz kimliğiyle gönderilir, servis yüklenen JPEG’i aynı kimliğin saklanan analiz görüntüsüyle karşılaştırır. Kına’da iki kutu 38,95 saniyede tek 600 × 212 RGBA maske döndürdü. Farklı fotoğraf aynı kimlikle gönderildiğinde HTTP 409 alındı. Çıktı `output/g06-g09-a50/` içinde yerel kalır.

06 yalnız onaylanmış kesitin alfa alanını kullanır. Fotoğraf kesitlerinde kaynak parlaklık dağılımı hedef ton etrafında yeniden eşlenir. Ürün fotoğrafı, kimlik, maske koordinatları ve uygulanan renk yerel tasarımla birlikte geri açılır. Ham oda fotoğrafı paylaşılan talep paketine eklenmez. Yerel kayıt testi konumu, maskeyi, rengi ve fotoğraf değişince eski kesitin geri gelmemesini doğruladı. Eşya kaldırma kalitesi teslim planında G09 olarak açık.

### A50 fiziksel yeniden kabulü

Kullanıcının A50’de seçtiği Kına fotoğrafı servise önceki R05 JPEG kopyası olarak gönderildi (SHA-256 başlangıcı `4b1a25deda94`). İki ayrı görünür perde bölgesi çizildi. SAM önizlemesi kabul edildi, kesit **Kina Perdesi** olarak adlandırıldı ve listedeki kutu işaretlenerek **Uygula** seçildi. Eşyalar kapalıyken **Bu Mekânla Tasarla** bu onaylı parçayı özgün fotoğraf üzerinde açtı.

06 ekranında Siyah, Bordo, Krem ve Pembe fiziksel olarak görüldü. Soldaki ve sağdaki seçili kumaş değişti. Örneklenen koltuk bölgesi dört görüntüde piksel düzeyinde aynı kaldı. Yaprak kenarlarının sonucu SAM sınırına bağlı. Krem uygulanıp **SAM R05 Kabul** adıyla kaydedildi. Uygulama tamamen kapatıp açıldıktan sonra renk, konum ve ad geri geldi. İlk açılışta pasif Renk düğmesi, fotoğraftaki maskeli perdeye dokununca etkinleşti. Telefonda kaydedilen 600 × 209 RGBA kesit, ürün ve analiz kimliği, sınır koordinatları ve krem renk değeri kontrol edildi. Balon, LED, çiçek ve koltuk üzerinde ayrı fiziksel renk kabulü yapılmadı. G09 eşya kaldırma kalitesi açık.
