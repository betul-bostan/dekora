# G05–G06 · Yerel mekân analizi

## Sergi anlatımı

- **SegFormer** · `room_analyzer.py`, `RoomAnalyzer.analyze_bytes` ve `project_semantic_labels`. ADE20K ile eğitilmiş NVIDIA SegFormer-B0 (`nvidia/segformer-b0-finetuned-ade-512-512`, revizyon `489d5cd81a0b59fab9b7ea758d3548ebe99677da`) her bölge için anlamsal sınıf skorları verir. EXIF yönü düzeltilmiş fotoğrafın en-boy oranına önce skorlar aktarılır, sonra en yüksek skorlu sınıf seçilir. Projeksiyon 1024 piksellik uzun kenarla sınırlandırılır ve maske çıktı koordinatları yönü düzeltilmiş fotoğrafın tam çözünürlüğüne taşınır.
- **Mobilya kenarı düzeltmesi** · `room_analyzer.py`, `exclude_furniture_edges`. En az 0,45 güvenli bir YOLO kutusunun içinde, SegFormer’in mobilya olarak gördüğü bölgeye bitişik duvar ve zemin pikselleri belirsiz sayılır. Kutunun tamamı silinmez. Bu yöntem modelin görmediği mobilyaları tamamlayamaz.
- **YOLO11n** · `room_analyzer.py`, `RoomAnalyzer.analyze_bytes`. Yerel `yolo11n.pt` ağırlığı korunur (Ultralytics 8.3.235, SHA-256 `0ebbc80d4a7680d14987a577cd21342b65ecfd94632bd9a8da63ae6417644ee1`). Oda akışı modelin `couch`, `chair` ve `dining table` sınıflarını kullanır. Diğer eşya sınıfları bu akışta kutu olarak verilmez. Giriş boyutu 640’tan 768’e, güven eşiği 0,25’ten 0,20’ye değişti. NMS IoU eşiği 0,70. Renk kanallarının doğru çevrilmesi için model yönü düzeltilmiş PIL fotoğrafını alır, kutular aynı fotoğraf koordinatına döner.
- **YOLOE ve SAM** · `curtain_analysis.py`, `CurtainAnalyzer.analyze` perde için yerel `yoloe-11s-seg.pt` ve önceden hazırlanmış perde/kumaş profilini kullanır. Oda perde aday eşiği 0,06, koruma sınıfları 0,25. `sam_parts.py`, `extract_parts` ve `_detections` organizatör akışında seçili perde, koltuk ve çiçek hedeflerini SAM ViT-B’ye kutu rehberi olarak verir. Organizatör YOLOE ön eşiği 0,12, kabul eşikleri perde 0,18, koltuk 0,40, çiçek aranjmanı 0,30 ve diğer çiçek hedefleri 0,36–0,40. YOLO11n organizatör koltuk ön eşiği 0,40. Avize, ışıklı kemer ve özel dekor türleri bu tespit profillerinde açık hedef değildir. SAM seçili parçanın maskesini çıkarır, tür etiketi üretmez.
- **Flutter** · `room_analysis_page.dart`, `_correctResult` mevcut yanlış kutuları çıkarır. `organizer_cutouts.dart` üzerindeki **Düzenle / Parça Ekle** ile eksik veya hatalı kesit için elle alan çizilebilir. Müşteri ekranında kutu ekleme işlemi mevcut değildir.

Piksel maskeleri ve kutular görsel analize hizmet eder. Fiziksel cm tahmini ve doğruluk yüzdesi bu ölçümün kapsamı dışındadır.

## Ölçüm ve görsel gözlemler

R01–R03 önceki yerel çıktılarıyla karşılaştırıldı. Üç girdi SHA-256 değeri önceki ve yeni isteklerde eşleşti. Yeni çıkarımlar Mac CPU üzerinde HTTP ile yapıldı; süreler A50 performansı değildir. Saniyeler çıkarım ve son işlem süreleridir. R02’nin iki zayıf mükerrer kutusu kaydedilen model çıktısına son filtre uygulanarak karşılaştırmadan çıkarıldı.

| Fotoğraf | SegFormer önce → sonra (sn) | YOLO önce → sonra (sn) | YOLO kutuları önce → sonra | Yüzey sınırında çıkarılan örnekleme pikseli |
|---|---:|---:|---|---:|
| R01 | 1,71 → 2,22 | 1,15 → 1,12 | Koltuk 0,74 ve masa 0,42 → koltuk 0,72 ve masa 0,57 | 3.099 |
| R02 | 1,60 → 4,89 | 0,49 → 3,12 | Koltuk, iki sandalye, masa → koltuk 0,92, sandalye 0,79 ve 0,62, masa 0,41 | 3.017 |
| R03 | 1,48 → 2,39 | 0,39 → 1,10 | Koltuk 0,94 → koltuk 0,94 ve cam sehpa 0,22 (`dining table`) | 1.244 |

- **R01** · Duvar ve zeminin ana alanları benzer. Zemine taşan bazı mobilya sınırları daraldı. Cam sehpa genel masa etiketiyle tespit edildi. YOLOE dar bir perde parçası buldu; lambader ve vazodaki çiçek oda YOLO profiliyle kutulanmadı.
- **R02** · Masa etrafındaki sandalyeler ve koltuk kutulandı. 0,26 ve 0,23 güvenli iki ek kutu ayrı mobilya yerine mevcut sandalyenin üstüne biniyordu. `suppress_weak_duplicates` aynı sınıfta, yakın merkezli ve büyük ölçüde kapsanan zayıf kutuları eler; ayrı sandalyelerin merkezlerini karşılaştırır. Yan sehpalar ve avize kutulanmadı. Görünen perdeye rağmen YOLOE kabul edilebilir perde döndürmedi. Ayna ve dolap çevresinde duvar maskesi karışması sürüyor.
- **R03** · Önceki çalışmada kaçan cam sehpa yeni çıktıda düşük güvenle kutulandı. Koltuk korundu. Kapı yakınındaki yüzey sınıfı karışması sürüyor. Perde/kumaş adayı güvenli sonuç sayılmadı. Sarkan aydınlatmalar oda tespit sınıfları arasında bulunmuyor.
- **Organizatör örneği** · Yerel arşivden R01–R03 dışında `03_ortusen_dekor.jpg` incelendi. Yeni yüklenen bir fotoğraf olmadığı için bu örnek seçildi. SAM/YOLOE isteği 84,06 sn sürdü; dört çiçek adayı (0,47, 0,49, 0,48, 0,45) ve bir kategorisiz altın dekor kesiti döndü. Merkezdeki fon perde, bütün çiçek kemeri ve sahne dekorları ayrı ürünler olarak bulunmadı. Kategorisiz kesite sınıf atanmadı. HTTP ölçümünde YOLOE, SAM ve hazırlık için ayrı süre ölçülmedi.

Üç oda maskesinin boyutları ve kutuların EXIF sonrası fotoğraf sınırları içinde kalması doğrulandı. R02, bu üç örnek içinde belirgin süre artışı gösterdi. Yer gerçeği etiketleri kullanılmadığı için doğruluk, IoU veya geri çağırma yüzdesi raporlanmadı.

Son servis R02 ile ayrıca doğrulandı. Mükerrer kutular elendikten sonra dört kutu kaldı ve maske boyutları geçti. Bu istekte SegFormer 2,97 sn, YOLO 1,87 sn, oda analiz çekirdeği toplam 19,98 sn sürdü. A50’de uygulama açıldı ve `adb reverse tcp:8767 tcp:8767` üzerinden `/health` HTTP 200 döndü.
