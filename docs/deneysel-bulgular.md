# DEKORA deneysel bulgular

G19, G24 ve G25 için mevcut G05–G22 deney ve kabul kayıtları birleştirildi. Yeni çıkarım veya derleme yapılmadı. A50 testinde telefonda görülen davranış ile Mac'te çalışan servisin süreleri ayrı değerlendirilir. Bir güven skoru modelin tek adayına aittir. Etiketli bir değerlendirme kümesi olmadan mAP, IoU doğruluğu veya genel başarı yüzdesi çıkarılamaz.

## Oda analizi ve nesne tespiti

### G05–G06 karşılaştırması

Aynı R01–R03 kaynakları SHA-256 ile eşleştirildi. Süreler Mac CPU üzerinde saniye cinsinden çıkarım ve son işlemdir.

| Fotoğraf | SegFormer önce → sonra | YOLO11n önce → sonra | Son durum |
|---|---:|---:|---|
| R01 | 1,71 → 2,22 | 1,15 → 1,12 | Koltuk 0,72 ve masa 0,57. Bazı mobilya sınırlarının zemine taşması azaltıldı. |
| R02 | 1,60 → 4,89 | 0,49 → 3,12 | Koltuk 0,92, iki sandalye 0,79 ve 0,62, masa 0,41. Zayıf yinelenen iki kutu süzüldü. Ayna ve dolap yakınında sınıf karışması kaldı. |
| R03 | 1,48 → 2,39 | 0,39 → 1,10 | Koltuk 0,94 ve düşük güvenli sehpa 0,22. Kapı çevresi karışabildi. |

R02'de ayrı servis kontrolü 2,97 sn SegFormer, 1,87 sn YOLO ve 19,98 sn oda analiz çekirdeği verdi. Bu ayrı istek ilk tablonun tekrar ortalaması değildir. [G05–G06 raporu](../experiments/room-analysis/G05_G06_REPORT.md)

### Daha geniş dekor profili

| Örnek | Oda analizi, sn | Ek YOLOE, sn | Otomatik SAM isteği, sn | Doğrulanan ek adaylar |
|---|---:|---:|---:|---|
| Salon | 48,41 | 8,85 | 86,23 | İki sehpa |
| Kına | 10,18 | 3,89 | 51,57 | Sehpa ve avize |
| Düğün | 10,47 | 3,78 | 56,27 | Sehpa ve avize |

Bu tekil Rosetta CPU ölçümlerinde Salon isteği derlemeyle çakıştı. SAM sütunu tam HTTP isteğidir. Sonraki eşdeğer telefon girdilerinin Mac servis süreleri 13,24 / 10,83 / 9,55 sn oldu. Salon TV kutusu 0,31, yanlış perde adayı 0,062 idi. Sonraki filtre TV'yi perde diye işaretleyen adayı eledi. Kına'da karşı yarı taraması iki aranjmanı 0,32 ve 0,38 ile verdi. Başka Kına çalıştırmasında 0,51 ve 0,35 çiçek, 0,54 avize kaydedildi. Düğün R06 için aranjmanlar 0,42 ve 0,49 geldi. Bu sayılar farklı çalıştırmaların gözlemleridir. [G06–G08 sonuçları](../experiments/room-analysis/G06_G07_REPORT.md)

### R07 ve R08 fiziksel kabul girdileri

- **R07 Salon, Mac servis kaydı.** A50’deki girdinin özetiyle eşleşen `c252cb0e0e5a4ea39a59ee635422a914` yerel kaydında SegFormer 1,285 sn, YOLO11n 0,606 sn, ek YOLOE 2,152 sn ve çekirdek analiz 5,360 sn. Çekirdek sayaç tüm telefon beklemesini kapsamaz. TV 0,9354, sandalye 0,8425 ve koltuk 0,8256 YOLO11n çıktılarıdır. Sehpa 0,9360 ek YOLOE çıktısıdır. Perde benzeri 0,0868 güvenli aday reddedildi. A50’de ana duvar, zemin ve dört kutu görüldü. Lambader elle seçildi.
- **R08 Organizasyon, A50.** Beş sandalye ve bir sehpa adayı geldi. Bir sandalye seçilip kataloğa kaydedildi ve müşteri editöründe yerleştirildi. Bu kabul kaydında aday başına güven skorları ve uçtan uca SAM süresi bulunmuyor.

R07 kaynağı [Adele Berenstein, Living room area](https://commons.wikimedia.org/wiki/File:Living_room_area.jpg), CC BY 2.0. R08 kaynağı [SAHAYA RAJAN S, Stage arrangement](https://commons.wikimedia.org/wiki/File:Stage_arrangement.jpg), CC0 1.0. [A50 kabul raporu](teslim-oncesi-rapor.md)

## SAM, renk ve sentez

| Deney | Ölçülen süre | Sonuç ve sınır |
|---|---:|---|
| Kına tülü, üç elle çizilmiş kutu | 44,31 sn | Görünür çapraz tül ve iki yandaki kumaş parçaları tek kesitte birleşti. Koltuğun örttüğü bölüm eklenmedi. |
| Kına çiçeği, geniş kutu / beş dar kutu | 46,98 / 31,75 sn | Dar kutular arka plan bulaşmasını azalttı. Stand kenarında hâlâ şerit görüldü. |
| Kına perde, iki alan | 56,16 sn | Tek 600 × 214 RGBA. İnce kenarlarda eksik piksel görüldü. Başka istekte 600 × 212 RGBA 38,95 sn sürdü. |
| Düğün otomatik SAM, önce / eşik sonrası | 38,63 / 37,27 sn | 0,85 koltuk tespiti korundu. 0,36 yanlış sandalye daha yüksek kabul eşiğinde elendi. |
| Kına Pileli Bordo Fon → krem | 474,817 ms bölgesel çizime kadar, 501,459 ms ilk görüntünün alınmasına kadar | Mac Flutter test motoru, 320 × 220, tek soğuk örnek. Dosya, maske ve shader hazırlığı dahil. A50 kare süresi veya saf shader süresi ölçülmedi. |
| Spektral G09 HTTP, R05 / R06 / R04 | 22,24 / 21,66 / 14,12 sn | R05 ve R06 için yerel önizleme üretildi. R04'te köşe desteğiyle 1448 × 1086 PNG döndü. Örtülü geometri ve dokular tahmini. |
| Spektral G09, R07 | Kabul kaydında süre yok | Kesintisiz zemin dokusu yetersizdi. Güvensiz önizleme reddedildi, özgün fotoğrafla editör açıldı. Kullanıcı sınırlılığı kabul etti. |

[SAM deneyleri](../experiments/room-analysis/G06_G07_REPORT.md) · [Spektral deney](../experiments/room-analysis/G09_SPECTRAL_REPORT.md) · [R04 incelemesi](../experiments/room-analysis/G09_CORNER_REPORT.md) · [Teslim öncesi performans kaydı](teslim-oncesi-rapor.md)

**Devreye alınmayan seçenekler.** YOLO-World S v2, Salon/Kına/Düğün için 0,27 / 0,40 / 1,17 sn ek tespit verdi. Salon koltuğunda yanlış sınıf oluştu ve yeni sehpa adaylarının bir bölümü SAM kabulünü geçmedi. Big-LaMa deneylerinde geniş örtülü yüzeylerde yama ve geometri bozulması görüldü. Bu sonuçlar çalışan spektral önizlemenin ölçümleri değildir. [YOLO-World karşılaştırması](../experiments/room-analysis/G06_G07_REPORT.md) · [Big-LaMa deney kaydı](../experiments/room-analysis/G09_LAMA_REPORT.md)

## A50 AR oturumları

Önceden kaydedilmiş `ar_sessions.jsonl` dosyasının üç tamamlanmış debug oturumu. Süreler milisaniye. Kamera isteği–AR ekranı ve AR ekranı–kamera izleme alanları ikinci sürümde eklendi.

| Oturum | İstek → AR ekranı | AR ekranı → kamera takibi | İlk yüzey rehberi | Dokunma → dekor | Oturum toplamı |
|---|---:|---:|---:|---:|---:|
| Önceki başlangıç düzeni | Ölçülmedi | Ölçülmedi | 29.325 | 1.096 | 86.564 |
| Güncellenen başlangıç, 1 | 94 | 4.353 | 6.965 | 1.040 | 59.357 |
| Güncellenen başlangıç, 2 | 101 | 4.254 | 46.983 | 814 | 53.814 |

İlk sürüm sayacı panel hazırlığından sonra başlıyordu. Yüzey, ışık ve telefon hareketi koşulları kayıtlar arasında eşleştirilmedi. Bir güncel oturum daha kısa, diğeri daha uzun sürdü. Genel bir hızlanma oranı çıkarılamaz. Release A50 kabulünde kamera izni, yüzeye yerleşim, mavi rehberin gizlenmesi ve Galeri PNG'si gözlendi. Release oturumu için karşılaştırılabilir süre dizisi rapora alınmadı. [Fiziksel kabul](teslim-oncesi-rapor.md#g22--a50-release-kurulumu) · [Ölçüm kodu](../lib/ar_experiment/evimde_gor_page.dart#L67)

## Eksik ölçümler

- Etiketli, temsil gücü olan bir oda ve etkinlik kümesinde SegFormer IoU, YOLO/YOLOE hassasiyet ve duyarlılık, SAM maske IoU. Mevcut gözlemler örnek bazındadır.
- Düzenli tekrarlar, medyan ve yüzdelikler. Bazı karşılaştırmalarda donanım, işlem yükü, çözünürlük veya istem profili değişiyor.
- SAM görüntü kodlama, kutu oluşturma, maske çözme, ağ ve PNG çıktısının güncel tüm isteklerde ayrı süreleri. Bazı eski deneylerde ayrıntı var.
- Fotoğraf, katalog ve organizatör renk yolunun A50 soğuk/sıcak önizleme süreleri ve gerçek kare süreleri. Krem tek örneği Mac'te ölçüldü.
- R07 güvenli ret süresi, spektral sentezin ayrı aşama süreleri ve daha geniş görüntü kümelerinde üretim ve ret oranları.
- Aynı yüzey, ışık ve hareketle debug/release AR performans kıyaslaması. Konum sapması, gerçek ölçek hatası ve uzun oturum pil/bellek tüketimi ölçülmedi.
- R08 tekil tespit güvenleri, cihazdan görülen uçtan uca ağ süresi ve tekrarlanabilir gecikme dağılımı.
