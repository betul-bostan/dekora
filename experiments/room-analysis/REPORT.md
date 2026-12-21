# SegFormer + YOLO yerel oda deneyi — 24 Kasım / 1 Aralık 2026

## Kapsam ve modeller

Bu deney 03 — Mekânını Ekle girdilerinin, 04 — Mekân Analizi için bağımsız
yerel Python ortamında işlenmesidir. 05 — Organizasyonunu Tasarla ekranına veya
başka bir Flutter/servis akışına entegrasyon yapılmamıştır. Organizatör SAM
deneyinden ayrıdır.

İlk deney 24 Kasım 2026'da yapıldı. Aynı giriş hash'leri, sabit model kimlikleri
ve bağımlılık ortamıyla 1 Aralık 2026'da yeniden çalıştırıldı; aşağıdaki süreler
son doğrulama çalışmasına aittir. Sınıflar, güvenler ve kutular önceki çalışmayla
aynı kaldı.

- SegFormer: `nvidia/segformer-b0-finetuned-ade-512-512`, sabit revision
  `489d5cd81a0b59fab9b7ea758d3548ebe99677da`. `wall=0` ve `floor=3` eşlemesi
  tahmin edilmeden checkpoint `id2label` yapılandırmasından okunmuştur.
- YOLO: Ultralytics `8.3.235`, `yolo11n.pt`, SHA-256
  `0ebbc80d4a7680d14987a577cd21342b65ecfd94632bd9a8da63ae6417644ee1`.
  Gerçek `model.names` eşlemesi `chair=56`, `couch=57`,
  `dining table=60` olarak doğrulanmıştır. Özel dekor ürünleri destekleniyor
  varsayılmamıştır.
- Bağımlılıklar `requirements-experiment.txt` içinde sabitlenmiştir. Ayrıntılı
  model, eşik, kutu, süre ve koordinat kayıtları Git dışındaki sonuç JSON'ları
  ile `output/run_environment.json` içindedir.

SegFormer kod/ağırlıkları NVIDIA Source Code License kapsamında yalnız
ticari olmayan araştırma/değerlendirme kullanımına izin veren koşullar taşır.
YOLO11 için Ultralytics AGPL-3.0 ve Enterprise seçeneklerini belirtir. Bu yerel
deney ticari ürün lisansı sağlamaz; dağıtım öncesi uygun checkpoint/model ve
lisans yolu ayrıca kararlaştırılmalıdır.

Resmî kaynaklar:

- https://huggingface.co/nvidia/segformer-b0-finetuned-ade-512-512/tree/main
- https://github.com/NVlabs/SegFormer/blob/master/LICENSE
- https://docs.ultralytics.com/models/yolo11
- https://github.com/ultralytics/ultralytics/blob/main/LICENSE

## Ortam ve süreler

Gerçek cihaz Apple M1 MacBook Air (8 GB), fakat mevcut Python 3.11.7 ortamı
x86_64/Rosetta süreci olarak çalıştı. PyTorch 2.2.2 MPS aygıtını kullanılabilir
görmediği için çıkarımlar CPU'da yapıldı. Bunlar Samsung Galaxy A50 süreleri
değildir.

- SegFormer yükleme: 0,171 sn; YOLO yükleme: 0,118 sn. Ağırlık indirme süresi
  yükleme veya çıkarıma dahil değildir.
- R01: SegFormer 1,395 sn; YOLO 0,874 sn.
- R02: SegFormer 3,997 sn; YOLO 0,784 sn.
- R03: SegFormer 1,369 sn; YOLO 0,327 sn.

## Fotoğraf sonuçları ve görsel hatalar

- R01: YOLO bir `couch` (0,745) ve bir `dining table` (0,419) üretti. Koltuk
  kutusu geniş ama anlamlıdır; sehpa COCO'nun `dining table` sınıfıyla düşük
  güvenli eşleşmiştir. Duvar çoğunlukla bulunurken çerçeve/nesne ve tavan
  sınırlarında taşma; zeminde parçalanma ve yanlış alt bölgeler görüldü.
- R02: Bir `couch` (0,883), iki `chair` (0,740 ve 0,541) ve bir
  `dining table` (0,335) üretildi. Sandalye ve masa kutuları örtüşüyor; masa
  kutusu geniş ve düşük güvenli. Zemin genel olarak bulunuyor ancak nesne
  çevresine taşıyor; koyu duvar, dolap, cam ve tavan sınırlarında duvar
  sınıflandırma hataları var.
- R03: Yalnız bir `couch` (0,945) üretildi. Görünür cam sehpa `dining table`
  olarak bulunmadı; sandalye tespiti de yok. Duvar maskesi kapı, dolap, TV ve
  mobilya çevresine taşıyor; zemin kısmi ve halı/masa çevresinde parçalı.

SegFormer 512×512 sınıf haritasının tam çözünürlüğe en yakın komşuyla
taşınması sınırları basamaklı ve kaba yapar. YOLO sınıfları COCO sözlüğüyle
sınırlıdır. Referans piksel maskesi veya doğrulanmış kutu etiketi olmadığı için
IoU, mAP ya da doğruluk yüzdesi hesaplanmamış ve uydurulmamıştır.

Üç fotoğrafta da duvar/zemin maskelerinin EXIF yönü uygulanmış görüntünün tam
boyutunda olduğu ve bütün YOLO kutularının görüntü sınırları içinde kaldığı
otomatik olarak doğrulandı. Model çağrısı, görüntü yönü ve koordinat dönüşümü
noktalarında yöntem, girdi, çıktı, amaç ve sınırlılıkları açıklayan Türkçe
yorumlar deney kodunda yer alır.

## Yerel HTTP servis doğrulaması — 1 Aralık 2026

Ortak analiz çekirdeği CLI davranışı korunarak `GET /health` ve
`POST /analyze-room` uçlarına bağlandı. SegFormer ve YOLO süreç başına bir kez
yüklendi; CPU çıkarımları tek eşzamanlı analiz kilidiyle sıraya alındı. Çıktılar
benzersiz UUID klasörlerinde tutuldu ve yanıtta Mac dosya yolu yerine servis
köküne göre `/outputs/...` HTTP yolları verildi.

Çalışma anında `ipconfig getifaddr en0` ile doğrulanan yerel adres
`MAC_YEREL_IP`, kabul testindeki servis kökü `http://MAC_YEREL_IP:8765` idi.
Bu adres DHCP ile değişebilir; README'deki komut her çalıştırmada yeniden
uygulanmalıdır. Servis testten sonra kapatılmıştır.

- R01: `couch` 0,744532; `dining table` 0,419125.
- R02: `couch` 0,882534; `chair` 0,739483 ve 0,541354;
  `dining table` 0,334666.
- R03: `couch` 0,944844; görünür cam sehpa yine bulunmadı.

Üç yanıtta kaynak SHA-256 değerleri giriş kayıtlarıyla eşleşti; `analysisId`
değerleri birbirinden farklıydı. Yönü düzeltilmiş fotoğraf ve iki maske HTTP
üzerinden yeniden indirilerek tam analiz boyutları doğrulandı; kutular görüntü
sınırları içinde kaldı. Bozuk JPEG 400, desteklenmeyen biçim 415, aşırı piksel
ve dosya boyutu 413 yanıtı verdi. Bu yalnız yerel servis kabulüdür; Flutter veya
Samsung A50 uçtan uca analizi değildir.
