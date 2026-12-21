# R01 ve R02 yerel boş oda deneyi

## Yöntem

Orijinal R01 ve R02 dosyaları EXIF yönü uygulanarak okundu. Her sahnede
mobilya, taşınabilir dekor ve gölge maskeleri, görünür pencere/perde
koruma sınırları, oda çizgileri, renk örnekleri ve parke dörtlüsü elle
işaretlendi. R01 duvar çerçeveleri ve R02'nin sabit aydınlatma, klima ve
dolapları korundu. Mobilyaların örttüğü perde parçaları için aynı fotoğraftan
yakın kumaş örneği kullanıldı.

Duvar renkleri görünür yüzey örneklerinden mesafeye göre harmanlandı. R02'de
oda köşesinin iki yüzü ayrı renk örnekleriyle tamamlandı. Duvar–zemin sınırı
elle çizilen perspektif hattıyla sürdürüldü. Süpürgelik bu hattın üstünde
ayrı, ince, ışık ve gölge profilli bir şerit olarak çizildi. Her odanın
parke dokusu, kendi fotoğrafındaki görünür bir dörtlüden perspektif
dönüşümüyle alındı. Döşeme örneği yeni yüzeye geri yansıtıldı. Kenar
geçişi yalnız elle tanımlanan düzenleme maskesinin çevresinde yumuşatıldı.

Kayıpsız PNG'lerin boyutları R01 için 3300 × 2203, R02 için 7342 × 4900.
Düzenleme maskesinin dışında, işaretlenen koruma alanları dahil, kaydedilen
RGB pikselleri kaynakla bire bir eşleşti. Kaynak JPEG dosyalarının SHA-256
değerleri çalıştırma öncesi ve sonrası eşleşti. Karşılaştırma JPEG'leri
okuma kolaylığı için küçültüldü.

## Görsel gözlemler

- **R01** — Duvar–zemin çizgisi ve süpürgelik devam ediyor. Lambaderin
  bulunduğu perde kenarında ton/doku farkı, sol alt zeminde eski gölge izi
  ve yeni parkede tekrar deseni görülüyor. Görünür parke örneği dar.
- **R02** — İki duvar yüzü, köşe ve süpürgelik ayrılıyor. Sol zemindeki
  güneş izi ve parke ekleri düzenleme sınırında tam birleşmiyor. Bitkinin
  arkasındaki tül ve sağdaki aynanın alt bölümündeki yansımalar yaklaşık.
  Yeni duvar rengi, eski konsol hizasında belli oluyor.

Bu iki çıktı fotoğrafa özel, elle ayarlanmış kalite örnekleridir. Örtülü
yüzeylerin gerçek görünümü fotoğraftan doğrulanamaz.

## Çıktılar

Her oda için `output/empty-room-geometry/<oda>/comparison.jpg` yan yana
karşılaştırmadır. Aynı klasörde tam boyutlu kayıpsız `empty_room.png` ve
`edit_mask.png` bulunur. Kullanılan yerel betik `run_empty_room_geometry.py`.

## R01 v2

Orijinal ile v1 maskesi üst üste incelendi. Koltuğun arkasında ve altındaki
temas gölgesinin bir kısmı v1 maskesinin dışında kalmıştı. V1'in parke
örneğinin üst tarafı da bu gölgeli şeride giriyordu. V2'de yalnız bu şerit
elle maskeye eklendi. Daha aşağıdan iki parke örneği seçildi ve örnekler
elle hizalanan derzlerde değiştirildi. Örneklerin aydınlığı birbirine
yaklaştırıldı, sol alttaki görünür ışık geçişine göre yerel ton eklendi.
Lambaderin arkasında duvar ve perde, aynı kıvrım yönündeki görünür
piksellerden yumuşak biçimde sürdürüldü.

R01 v2 3300 × 2203 piksel. Kaydedilen PNG'de pencere ve perde koruma
alanlarının RGB değerleri orijinalle bire bir eşleşti. V2 düzeltme maskesi
dışında v1 ile piksel eşitliği doğrulandı. Orijinal JPEG ve v1 dosyalarının
SHA-256 değerleri değişmedi.

Koyu gölge ve lambaderin çevresindeki dikdörtgen ton farkı daha az belirgin.
Yakın görünümde yeni parkede yer yer tekrarlanan damar ve yumuşak doku,
orijinal parkede birleşim izi ve perdenin alt kısmında hafif yumuşama kalıyor.
Bu, yalnızca R01 için elle ayarlanmış bir kalite deneyi.

Orijinal, v1 ve v2 her üç panelde aynı ölçek ve kadrajla karşılaştırıldı.
Dosyalar `output/empty-room-geometry/R01-v2` altındadır:
`comparison.jpg`, `closeup-floor.jpg`, `closeup-curtain.jpg`, kayıpsız
`empty_room.png` ve `v2_correction_mask.png`.

`run_empty_room_geometry.py --r01-v2` yalnız v2'yi üretir.
