# G09 · Frekans tabanlı doku sentezi

Yerel ARM64 Python, OpenCV ve NumPy ile çalışan `run_g09_spectral.py`, özgün fotoğrafı, aynı kaynağın analiz klasörünü, otomatik birleşik maskeyi ve çıktı klasörünü sırasıyla alır. Yeni ağırlık gerekmedi. R05 ve R06 için önceki SegFormer, YOLOE ve SAM birleşik maskeleri kullanıldı. R04 için WebP kayıpsız PNG'ye çevrildi, mevcut analizin kaynak özeti doğrulandı ve otomatik birleşik maske yeniden oluşturuldu. Beş SAM kutusundan beşi kesit verdi.

Yöntem mimari etiketleri maskeden çıkarır. Her iki yanda tüm yüksekliği boyunca açık kalan, zemini görünen sütunlardan medyan ışık profili çıkarır. Temiz örneklerin yüksek frekanslı ayrıntılarından Fourier genlik dağılımını kestirir ve fazı değiştirerek yeni doku üretir. Bu yaklaşım karşıdan çekilmiş, birleşim çizgisi yataya yakın odaları varsayar. Maskenin dışındaki piksellerin eşitliği sonuç üretilirken kontrol edilir.

- R05 Kına, 1448 × 1086. İşleme alanı %57,50. Yatay sınır 682. satırda bulundu. Ana dekor kalktı, bordo duvar ve süpürgelik devam etti. Tavanda ışık izi, duvarın yanlarında hafif ton değişimi ve orta zeminde derz süreksizliği var. Karşılaştırma yerel `output/g09-spectral/R05/comparison.jpg` dosyasında.
- R04 Salon ve R06 Düğün. Her iki görüntüde de yeterli sayıda ve açıklıkta tam boy örnek sütunu bulunamadı. İki yandan örnek alma koşulu sağlanmadığı için yöntem sentezden önce durdu. Bu fotoğraflar için görsel çıktı yok.

Genel kabul sağlanmadı. Servis ve mobil uygulama entegrasyonu yapılmadı.

## İkinci sürüm · Bağımsız duvar ve zemin örnekleri

İlk yöntem, tüm düşey sütunları açık olan iki yan bölge arıyordu. Bu koşul sağlandığında önceki hesap korunur. Aynı otomatik maskeyle R05 yerel PNG çıktısının SHA-256 değeri ilk sürümle eşleşti. Servis yönü düzeltilmiş analiz JPEG'inden çalıştığı için servis çıktısında sıkıştırma kaynaklı farklar olabilir.

Yan bölgeler kapalıysa SegFormer duvar şeritleri ve zemin satırları ayrı süzülür. Farklı sütun gruplarındaki medyan ışık farkları ve dokunun frekans dağılımı kullanılır. Görünür parke sıralarının parlaklık değişimleri zemine taşınır. Pencereyle ciddi çakışma, yetersiz örnek, tutarsız duvar ve zemin sınırı gibi durumlarda özgün fotoğrafa dönüş sunulur.

Mac ARM64 üzerinde yerel HTTP denemesinde 04’ün çağırdığı uç nokta çalışma anında, analiz kimliğiyle bulunan fotoğraftan YOLOE, SAM ve SegFormer maskelerini birleştirerek PNG oluşturdu. Eski görsel onay klasörü okunmuyor. Kalite kontrolü ölçülebilen yüzey koşullarına dayanır. Kullanıcı önizlemeyi görüp 05’e aktarım kararını verir.

- R04 Salon · Özgün WebP’nin kayıpsız PNG kopyasıyla yeni analiz HTTP 200, önizleme HTTP 422. Pencere ile örtüşen perde maskesi nedeniyle yapıyı korumak için sentez yapılmadı.
- R05 Kına · HTTP 200, 22,24 sn. Bordo duvar ve süpürgelik devam etti. Tavanda ışık izi var.
- R06 Düğün · HTTP 200, 21,66 sn. Krem duvar ve parke oluştu. Sağ kapı kenarında yaprak ve stand kalıntıları, tavan silmesinde ton farkı ve parke derzlerinde süreksizlik görüldü. Görsel kabul kısmi.
- R02 ek salon kontrolü · HTTP 422. Pencere ve dekor çakışması nedeniyle güvenli dönüş doğrulandı. Dördüncü fotoğrafta başarılı sentez kanıtlanmadı.

Önizleme dosyaları yerel `output/g09-spectral-v2/` klasöründedir. Genel kullanımda düzgün, karşıdan görülen ve yeterli örnek sağlayan yüzeyler gerekir. G09 açık.

## G21 · R07 kabul edilen sınırlılık

A50 üzerinde R07 Salon için boş mekân üretimi kesintisiz zemin dokusu yetersiz olduğu için reddedildi. Özgün fotoğrafla editöre devam edilebildi. Kullanıcı bu sınırlılığı ve G21 sonucunu onayladı.
