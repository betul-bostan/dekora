# G09 · Birleşik dekor maskesiyle Big-LaMa

## Kaynaklar ve koşullar

Kod ve daha önce indirilen Places2 Big-LaMa ağırlığı Apache-2.0 lisanslı olarak yayımlanıyor. Mevcut resmî kaynak revizyonu `786f5936b27fb3dacd2b1ad799e4de968ea697e7`. Checkpoint SHA-256 değeri `fccb7adffd53ec0974ee5503c3731c2c2f1e7e07856fd9228cdcc0b46fd5d423`. [LaMa kaynak lisansı](https://github.com/advimman/lama/blob/786f5936b27fb3dacd2b1ad799e4de968ea697e7/LICENSE) · [Resmî çıkarım ve ağırlık bağlantısı](https://github.com/advimman/lama#inference) · [Places2 Big-LaMa model kartı](https://huggingface.co/smartywu/big-lama)

Deney Mac ARM64 CPU’da PyTorch 2.7.1 ile yerel çalıştırıldı. Ağırlık yeniden indirilmedi. Ayrı deney ortamında OmegaConf 2.3.0, Kornia 0.7.4 ve PyTorch Lightning 2.5.5 kuruldu. MPS veya A50 üzerinde model çıkarımı ölçülmedi.

R02, R05 ve R06’nın özgün dosyalarından üretilmiş, EXIF yönü uygulanmış analiz görüntüleri kullanıldı. `results.json` özgün dosyaların hash’lerini içerir. SegFormer’in dekor sınıfları, mevcut YOLOE silüetleri, algılanmış perdeler ve YOLO kutularıyla yönlendirilen mevcut SAM kesitleri birleştirildi. SAM ekleme için kutu içinde yeterli kapsama ve maske güveni arandı. Saf dikdörtgen kutular doğrudan silme maskesi olarak kullanılmadı. Birleşik maske dışında kalan pikseller çıktı PNG’sinde kaynakla birebir eşleşti. Gizli duvar ve zemin, model tahminidir.

Önceki `output/lama-sofa/.runtime/` içinde resmî kaynak ve ağırlık hazır olmalı. Önceden oluşturulmuş servis çıktılarıyla proje kökünden yeniden çalıştırma:

```sh
<arm64-python> experiments/room-analysis/lama_room_preview.py \
  experiments/room-analysis/output/g09-lama \
  R02=<R02-analiz-klasörü> R05=<R05-analiz-klasörü> R06=<R06-analiz-klasörü>
```

Her klasörde `comparison.jpg`, `mask.png` ve `lama.png` bulunur. Çıktılar, özgün fotoğraflar ve ağırlıklar Git dışında kalır.

## Görsel kabul

| Girdi | Birleşik maske | SAM kutu kesitleri | Maske / çıkarım / toplam | Görsel değerlendirme |
| --- | ---: | ---: | --- | --- |
| R02 · Salon | %24,06 | 7/7 | 10,29 / 69,82 / 81,78 sn | Koltuk ve sehpalar büyük ölçüde kaldırıldı. Sehpa ayaklarının izleri, parkede kopuk çizgiler ve koltuk arkasında yapay gri blok kaldı. |
| R05 · Kına | %43,05 | 5/5 | 18,33 / 97,25 / 116,75 sn | Koltuk ve başlıca dekorların bir bölümü kaldırıldı. Geniş koyu bir yüzey, stand silüetleri ve ışık izleri kaldı. Duvar ile zemin arasındaki geçiş doğal görünmedi. |
| R06 · Düğün | %45,99 | 11/11 | 14,93 / 111,09 / 126,40 sn | Koltuk, sandalyeler, çiçek kemeri ve avize kaldırıldı. Arkada perdeyi andıran geniş bir yüzey, zeminde stand çizgileri ve ışık yansımaları kaldı. |

Big-LaMa yükleme süresi ayrı ölçüldü ve 58,27 saniye sürdü. Tablodaki alan yüzdesi görüntüde silinmesi istenen piksel payıdır. SAM sayıları geometrik kontrolden geçen kesitleri gösterir. Görsel kabulü üç örnekte de başarısız. Çıktıların başarılı önizleme olarak sunulabilmesi için gizli duvar ve zeminin geometri ve doku bütünlüğü sağlanmalı.

LaMa servis akışına alınmadı. Port 8767’de çalışan servis üç analiz için de otomatik boş mekân isteğini HTTP 422 ve Türkçe açıklamayla yanıtladı. 04’teki **Orijinal Fotoğrafla Devam Et** seçeneği üzerinden mevcut 05 editörüne geçiş korunuyor. Ürün ekleme ve fiziksel A50 kabulü bu deneyde ölçülmedi.

## G09 v2 · Hata ayrıştırma

A50’de üç fotoğraf için aynı uyarının çıkma nedeni önceki servis uç noktasının her isteğe doğrudan HTTP 422 dönmesiydi. O kod yolu LaMa çağırmıyordu. Modelin çalışması ve görsel kabul, çevrimdışı deneyde ayrı incelendi.

İlk deney birleşik maskesinde YOLOE için bir örtücü nesne filtresi kullanıyordu. Bu filtre dekor profiline kayıtlı perde, çapraz tül, taht, çiçek ve balon kemeri, LED ve pano gibi sınıfların bir bölümünü maskeleme çağrısı dışında bırakıyordu. G09 artık mevcut YOLOE profillerinin bütün dekor sınıflarından silüet isteyebiliyor. Kesitler SegFormer ve SAM katmanlarıyla birleştirilir. Küçük kapalı delikler tamamlanır, ince kenarlara ek pay bırakılır. Tespit eşikleri ve 04 analizinin sınıf listesi korunur.

Yeni çalıştırmada özgün dosya ayrıca saklanır. `original.png` yönü düzeltilmiş analiz girdisi, `mask.png` birleşik silme maskesi, `lama-raw.png` LaMa'nın birleştirme öncesi RGB tahmini, `lama.png` maskenin içine uygulanmış çıktıdır. Son dosyada maske dışındaki piksellerin analiz girdisiyle kayıpsız eşleşmesi otomatik doğrulanır.

Servis sadece Mac'te görsel olarak incelenen çıktıları sunar. Yerel `output/g09-reviewed/<özgün-dosyanın-sha256-değeri>/review.json` kaydı, `analysis_sha256` ile yönü düzeltilmiş analiz JPEG'ine bağlanır. `verdict` değeri `rejected` ise `reason` içeriği kullanıcıya gösterilir. `approved` ise aynı klasördeki `lama.png` dosyasının SHA-256 değeri `preview_sha256` ile eşleşmeli ve görüntü boyutu analizle aynı olmalıdır. İstemci onay kararı gönderemez. Onaylanmış PNG mevcut önizleme diyaloğu üzerinden 05’e taşınır. Bu uç nokta isteğe bağlı ağır çıkarım başlatmaz. İsteğe özel elle işaretlenmiş alanların önizlemesi otomatik maske onayını paylaşmaz. Tüm görseller ve yerel karar kayıtları Git dışında kalır.

| Fotoğraf | İlk maske → yeni maske | Maske / LaMa | Yeni görsel ret gerekçesi |
| --- | ---: | ---: | --- |
| R02 Salon | %24,06 → %25,40 | 12,35 / 125,07 sn | Sarkıtların ve sağdaki perdenin görünür parçaları maske dışında. Ham model tahmininde parke çizgileri kırılıyor ve koltuğun arkasında yapay gri yüzey oluşuyor. |
| R05 Kına | %43,05 → %43,74 | 22,76 / 128,20 sn | Fener ve ışık izleri maskeden taşıyor. Ana dekoru kapatan geniş maskenin içinde ham model koyu bir duvar bloğu ve stand benzeri izler üretiyor. |
| R06 Düğün | %45,99 → %47,02 | 21,62 / 81,64 sn | Koltuk, sandalyeler, kemer ve avize kaldırıldı. Zeminde ince stand ve ışık izleri kaldı. Model, maskelenen arka duvarı perdeye benzeyen geniş bir yüzey olarak tahmin etti. |

Big-LaMa aynı yerel checkpoint ile Mac ARM64 CPU’da çalıştı ve 55,20 saniyede yüklendi. G09 v2’de ek dekor sınıfları aramaya açıldı. Bazı nesnelerin yine tespit edilmemesi ve geniş maskelerde görülen doku hataları görsel kabulü engelledi. Ham tahminde görülen hatalar birleştirme işleminden önce başlıyor. Üç fotoğrafın tamamı reddedildi. Ayrı gerekçeler `output/g09-lama-v2/<fotoğraf>/review.json` dosyasında, önce/sonra panoları aynı klasörde `before-after.jpg` dosyasında. Onaylı sonuç olmadığı için bu üç deneyden editöre boş oda aktarılmadı.
