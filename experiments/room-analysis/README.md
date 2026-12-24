# Müşteri mekânı analizi — yerel model deneyi

Bu klasör müşterinin kendi oda/mekân fotoğrafında yapılacak gerçek SegFormer
anlamsal segmentasyonu ve YOLO nesne tespiti deneyi içindir. Organizatörün
tamamlanmış dekor fotoğrafından insan yönlendirmesiyle ürün ayırdığı
`experiments/photo-extraction` SAM deneyinden ayrıdır. SAM, SegFormer veya
YOLO'nun yerine geçmez.

24 Kasım 2026'da R01–R03 fotoğrafları bağımsız Python ortamında gerçek
SegFormer ve YOLO çağrılarıyla işlendi. İzlenebilir deney kodu
`run_experiment.py`, sabit bağımlılıklar `requirements-experiment.txt`, yöntem
ve gözlem özeti `REPORT.md` içindedir. Ham fotoğraflar, yerel giriş kaydı,
ağırlıklar ve üretilen sonuçlar Git dışında kalır.

Bu başarı yalnız yerel deney kapsamındadır. Gerçek modelleri süreç başına bir
kez yükleyen yerel geliştirme HTTP servisi hazırlanmıştır; Flutter entegrasyonu
yapılmamıştır ve mobil Mekân Analizi akışının tamamlandığı anlamına gelmez.

## Klasörler

- `raw/`: Git dışında kalan özgün müşteri oda fotoğrafları.
- `output/`: Git dışında kalan gerçek sınıf maskeleri, nesne kutuları,
  bindirmeler, ölçüm kayıtları ve diğer türetilmiş deney sonuçları.
- `inputs.local.md`: Git dışında kalan fotoğraf kaynak/izin ve dosya kayıtları.
- `room_analyzer.py`: CLI ve HTTP servisinin kullandığı ortak gerçek analiz
  çekirdeği.
- `service.py`: `GET /health` ve `POST /analyze-room` geliştirme servisi.
- `verify_http_service.py`: R01–R03 ile gerçek HTTP kabul kontrolü.

Boş `raw/` ve `output/` klasörleri yalnız `.gitkeep` işaretçileriyle izlenir.
Özel fotoğraf, yerel kayıt veya üretilmiş sonuç `git add -f` ile eklenmez.

## Fotoğraf adlandırması

İlk üç fotoğraf kimliği `R01`, `R02`, `R03` olarak kullanılır. Mevcut gerçek
dosya adları şöyledir:

- `R01.jpg`
- `R02.jpg`
- `R03.jpg`

JPG, JPEG veya PNG kullanılabilir. Özgün dosya yeniden sıkıştırılmaz,
döndürülmez veya üzerine yazılmaz. Dosyanın gerçek adı, kaynağı/kullanım izni,
özgün piksel boyutu, EXIF/yön bilgisi ve deney başlangıcında hesaplanacak
SHA-256 değeri `inputs.local.md` içine kaydedilir. Henüz bulunmayan bilgi
“bekleniyor” olarak kalır; tahmin edilmez.

## Çıktı sözleşmesi

- SegFormer ve YOLO aynı `R01`/`R02`/`R03` fotoğraf kimliğini kullanır.
- SegFormer sınıf haritası ile duvar/zemin maskeleri ve YOLO sınıf/kutu/güven
  sonuçları model girdisinin küçültülmüş koordinatında bırakılmaz; EXIF yönü ve
  yeniden boyutlandırma dönüşümleri kaydedilerek özgün fotoğraf piksel
  koordinatlarına geri taşınır.
- Her sonuç fotoğraf kimliği, özgün genişlik/yükseklik, model/checkpoint veya
  ağırlık sürümü, sınıf haritası ve çalışma zamanı ölçümüyle ilişkilendirilir.
- Bilgisayarlı görü; yön düzeltme, yeniden boyutlandırma, maske/kutu koordinat
  dönüşümü, bindirme ve ilerideki 2B yerleşim/engel kontrolünü yapar. Fotoğraftan
  referans olmadan santimetre veya gerçek 3B çarpışma sonucu üretmez.

## İlgili ekranlar

- 03 — Mekânını Ekle: `docs/arayuzler/03_mekanini_ekle.png`
- 04 — Mekân Analizi: `docs/arayuzler/04_mekan_analizi.png`
- Sonucun ileride kullanılacağı ekran 05 — Organizasyonunu Tasarla:
  `docs/arayuzler/05_organizasyonunu_tasarla.png`

Gerçek SegFormer ve YOLO yerel deneyde çalışmıştır ancak henüz uygulamaya
entegre değildir. Derin Öğrenme,
SegFormer, YOLO, Bilgisayarlı Görü ve AR zorunlu ürün kapsamındadır. Yöntemler
kodlandığında yöntem, girdi, çıktı, kullanım amacı ve önemli sınırlılık gerçek
uygulama noktalarında Türkçe açıklayıcı yorumlarla belirtilecektir. AR'deki
aynalanmış yazı ile rehber/bekleme sorunları bu deney hazırlığıyla çözülmüş
sayılmaz ve açık kalır.

## Deney kabul koşulları

1. En az iki gerçek müşteri oda fotoğrafı aynı deney sözleşmesiyle işlenir;
   R01–R03 kayıtları kaynak/izin bilgisi olmadan çalıştırılmaz.
2. SegFormer gerçek fotoğraftan gerçek sınıf haritası ve duvar/zemin maskesi;
   YOLO aynı fotoğraftan gerçek sınıf, güven ve kutu sonuçları üretir. Sabit,
   elle hazırlanmış veya başka fotoğrafa ait sonuç model çıktısı sayılmaz.
3. Farklı fotoğraflar farklı sonuç verir. Desteklenen nesne yoksa boş YOLO
   listesi normal sonuçtur; model/bağlantı hatasıyla karıştırılmaz.
4. Model kimliği/sürümü, sınıf eşlemesi, özgün boyut/yön, SHA-256, süre ve
   koordinat dönüşümü kaydedilir. Maske ve kutular özgün fotoğraf üzerinde
   bindirme olarak görsel denetime açılır.
5. Bu klasördeki deney tek başına mobil entegrasyon değildir. Tam kabul için
   telefonun seçtiği fotoğrafın uygulama akışından analiz edilmesi ve gerçek
   sonuçların ekran 04 üzerinden ekran 05 yerleşimine/uyarısına etki etmesi
   ayrıca kanıtlanacaktır.

## Yerel HTTP servisini başlatma ve durdurma

Proje kökünde, ayrı deney ortamı hazırlandıktan sonra:

```sh
experiments/room-analysis/.venv/bin/pip install -r experiments/room-analysis/requirements-experiment.txt
experiments/room-analysis/.venv/bin/uvicorn service:app --app-dir experiments/room-analysis --host 0.0.0.0 --port 8765
```

`Application startup complete` görülmeden servis hazır sayılmaz. Hazırlık
durumu aynı Mac'te `http://127.0.0.1:8765/health` ile kontrol edilir. Durdurmak
için Uvicorn'un çalıştığı terminalde `Ctrl+C` kullanılır.

Telefon ve Mac aynı Wi‑Fi ağındayken Mac'in o andaki adresi tahmin edilmez:

```sh
ipconfig getifaddr en0
```

Komutun döndürdüğü adres `YEREL_IP` ise telefondan sağlık adresi
`http://YEREL_IP:8765/health` olur. macOS güvenlik duvarı gelen bağlantı için
izin isteyebilir. Bu geliştirme servisi yalnız güvenilen yerel ağda çalıştırılır;
internete açılmaz, yönlendiricide port açılmaz, tünel veya bulut dağıtımı
yapılmaz.

Fotoğraf yükleme örneği:

```sh
curl -F "file=@experiments/room-analysis/raw/R01.jpg;type=image/jpeg" http://YEREL_IP:8765/analyze-room
```

Yanıttaki `/outputs/...` yolları Mac dosya yolu değildir; istemci bunları
isteği gönderdiği `http://YEREL_IP:8765` servis köküyle birleştirir. Servis
JPEG/PNG, 20 MiB dosya ve 40 milyon piksel sınırı uygular; CPU analizlerini tek
sırada yürütür. Boş eşya listesi başarılı analiz olabilir, model hatası değildir.

## Yerel oda önizlemesi

04 — Mekân Analizi ekranında Duvar ve Zemin açıkken Eşyalar'ı kapatıp
“Bu Mekânla Tasarla”ya bas. Flutter, analiz kimliğine bağlı
`POST /analyses/{analysis_id}/empty-room-local` isteği gönderir.
Servis aynı analizin yönü düzeltilmiş fotoğrafını kullanır. SegFormer eşya
sınıfları ve GrabCut kenar ayrımı silüeti belirler. YOLO kutuları aramayı
sınırlar. Pencere ve perde sınıfları düzenlemenin dışında korunur.
R01 V2'deki yüzey yaklaşımı, görünen duvar–zemin sınırından süpürgelik
çizgisini devam ettirir ve temiz komşu zemin dokusunu örnekler. Yöntem
yeterli kanıt bulamazsa 04'te “Orijinal Fotoğrafla Devam Et” seçilebilir.
Başarılı bir önizleme, kullanıcı onayından sonra 05'te açılır.

Orijinal R01 ve R02 gerçek modellerle yerel HTTP uygulaması üzerinden
denendi. R01'de görünür duvar–zemin sınırı yetersizdi. R02'nin ilk adayında
masa ve sandalye ayakları kaldı, parke ve duvar yamaları belirgindi.
Örtüşme kontrolü eklendikten sonra servis iki fotoğraf için de 422 döndürdü.
Doğal oda boşaltmanın genellenebildiği doğrulanmadı.

## R02 OpenAI Image API deneyi

Bağımsız betik, orijinal eşyalı R02 JPEG'ini `gpt-image-2` ile tek görüntü
düzenleme isteğinde kullanır. Mevcut YOLO tespitleri koltuk, yemek masası
ve iki sandalyenin yerini gösterdi. Fotoğrafta ayrıca sehpalar, minderler,
ince ayaklar ve gölgeler gözle kontrol edildi. Bunları kesmemek için
istek maskesiz hazırlanmıştır.
[OpenAI görüntü düzenleme sözleşmesi](https://developers.openai.com/api/reference/resources/images/methods/edit).

`experiments/room-analysis` klasöründe ağsız hazırlık için
`.venv/bin/python run_openai_r02_edit.py` çalıştır. Canlı deney için Mac'te zsh kullan:

```zsh
read -rs 'OPENAI_API_KEY?OpenAI API anahtarı: '
printf '\n'
export OPENAI_API_KEY
.venv/bin/python run_openai_r02_edit.py --send
unset OPENAI_API_KEY
```

`output/openai-image-edit/R02/` altında ağsız hazırlıkta
`comparison-before-api.jpg`, canlı başarıda üç panelli `comparison.jpg`,
ham API görüntüsü `openai-edited.png` ve deney bilgileri `result.json` oluşur.
Yerel adayda eşya ayakları ve duvar/zemin yamaları görünür. Canlı sonuç
incelemesinde kalan eşya ve gölge izleri, parke derzleri ve ışık bantları,
pencere ve perde, ayna ve dolaplar, kadraj ve geometri ayrı ayrı kontrol edilir.
Canlı sonuç bekliyor.

## Önceki Gemini uç noktası

Önceki `/analyses/{analysis_id}/empty-room` uç noktası, onay verilen
yönü düzeltilmiş fotoğrafın bir kopyasını işlenmek üzere Google'a gönderir.
Servis, Google'ın [resmî görüntü düzenleme örneğindeki](https://aistudio.google.com/docs/image-generation#gemini-image-editing)
`gemini-nano-banana-2.1` modeline tek REST isteği yapar. Düzenlenen görüntü
yerel prototipten bağımsızdır.

macOS zsh terminalinde, servisi başlatmadan önce anahtarı görünmeden gir:

```zsh
read -rs 'GEMINI_API_KEY?Gemini API anahtarı: '; printf '\n'
export GEMINI_API_KEY
```

Uvicorn'u yukarıdaki komutla aynı terminalde çalıştır. Servisi kapattıktan
sonra `unset GEMINI_API_KEY` kullan. Flutter yalnız `ROOM_ANALYSIS_URL`
alır. Anahtar olmadan orijinal fotoğrafla tasarım yapılabilir.

## Otomatik perde renk deneyi

`POST /analyze-room` mevcut SegFormer ve YOLO11n sonuçlarına ek olarak YOLOE
ile perdeyi arar. Renk düzenleme için fotoğrafla aynı piksel koordinatında
gerçek kumaş maskesi ve şeffaf kesit üretir. Fotoğrafa özel kutu veya maske
yoktur. Güvenilir kesit olmadığında uygulama perdeyi renk düzenlemeye açmaz.

- Model, [YOLOE yazarlarının YOLOE-11s metin istemli ağırlığı](https://huggingface.co/jameslahm/yoloe/blob/main/yoloe-11s-seg.pt).
  Yerel dosya `weights/yoloe/yoloe-11s-seg.pt`, SHA-256
  `8e439445c87338b79d9ce21dec109f4621e26df67e94d26ea1a98c1e64dce3e3`.
- Metin kodlayıcısı [Apple MobileCLIP-B-LT OpenCLIP](https://huggingface.co/apple/MobileCLIP-B-LT-OpenCLIP).
  Resmî `open_clip_model.safetensors` SHA-256
  `24e11895c9fd90221880f0530ea4c2de251056bf741db5a36028f69d73e092c3`.
  Resmî `tokenizer.json` ile birlikte yerel olarak indirilir. Python ortamı
  ve temel analiz modeli sürümleri korunur. Ağırlıklar yerel deney içindir.
  Dağıtım öncesi Ultralytics ve Apple lisansları ayrıca değerlendirilir.

Servis metin kodlayıcısını her istekte yüklemez. Deney klasöründe aşağıdaki
komutla yerel istem profilini bir kez hazırlayıp servisi yeniden başlat.

```sh
.venv/bin/python prepare_curtain_prompts.py /tam/yol/open_clip_model.safetensors /tam/yol/tokenizer.json
```

## Ek dekor tespiti

Aynı yerel YOLOE ağırlığı ek istem profilleriyle sehpa, avize ve doğrulanan dekor adaylarını üretir. Mevcut perde profili veya SegFormer çıktısı değişmez.
Model ve metin kodlayıcı dosyaları hazırsa ek profili bir kez oluştur:

```sh
.venv/bin/python prepare_curtain_prompts.py weights/yoloe/open_clip_model.safetensors weights/yoloe/tokenizer.json --decor
```

Yerel `weights/yoloe/decor_prompts.pt` ve `weights/yoloe/decor_prompts_v2.pt` hazır olunca servisi yeniden başlat. İlk profil sehpa ve avizeyi korur. İkinci profil ek dekor sınıflarını değerlendirir. Profil dosyaları yoksa temel analiz çalışır. Gerçek
fotoğraflardaki karşılaştırma ve kalan sınırlar [deney raporunda](G06_G07_REPORT.md).

## İlk perde deneyinin sonuçları

5 Aralık 2026 R06 deneyi, Mac CPU, 847 × 546. 1024 piksel giriş ve 0,06
güven eşiğinde `curtain` 0,116 güvenle ana çapraz kumaşı buldu. Diğer hedef
`draped fabric` de kullanıldı. Nihai HTTP analizinde bu hedef eşik üstü
ayrı bir sonuç üretmedi. Krem önizlemesinde 103.839 maske pikseli kullanıldı.
Maske dışındaki 358.623 pikselin aynı kaldığı doğrulandı. Koltuk ve çiçeklerde
görünür renk taşması gözlenmedi. Yan ve alt perde kanatları kısmen bordo
kalıyor. R06 gözlemi başka fotoğraflar için kabul sayılmaz. A50’de görsel
kabul kullanıcıya aittir.

R06 maske iyileştirmesinde YOLOE çekirdeğinin CIELAB renk dağılımı ve
SegFormer kumaş sınıfı, aynı perdenin görünür parçalarını birleştirmek için
kullanıldı. Koltuk maskesi yalnız bağlantı kurmada kullanıldı. Renk
uygulaması bu maskeyi ve çiçek/ışık koruma maskelerini dışarıda bıraktı.
Son yerel HTTP çıktısı 163.031 kumaş pikselini kapsadı. 299.431 maske dışı
piksel aynı kaldı. İki ana yan kanat ve koltuğun altından görünen kumaş
parçaları krem renge geçti. Çiçek ve koltuk kenarlarında ince bordo
şeritler kaldığından tam görsel kabul açık.
