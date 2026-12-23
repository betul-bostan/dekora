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
