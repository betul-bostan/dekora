# İlk fotoğraf çıkarımı deneyi — girdi hazırlığı

Ham fotoğraf klasörü:

`experiments/photo-extraction/raw`

Üç izinli gerçek organizasyon fotoğrafını buraya koyun. JPG/PNG uygundur;
orijinal çözünürlüğü koruyun. Ekran tasarımı referanslarını buraya koymayın.
Mümkünse farklı düzenler, bir örtüşme ve bir ince/ışıklı ürün örneği seçin.
Fotoğraflar üçüncü taraf servise yüklenmeyecek; yöntem/lisans seçimi sonraki iştir.

Ham fotoğraflar, yerel kaynak tablosu, referans maskeler ve deney çıktıları
.gitignore ile Git dışında tutulur. Yalnız boş klasör işaretçisi izlenebilir.
`git add -f` kullanmayın. Fotoğraf izin bilgisi bilinmiyorsa işleme başlamadan
netleştirilecek; fotoğrafın internette bulunması kullanım izni sayılmaz.

## Kısa girdi tablosu

Bu şablon genel bilgi içindir. Dosyaya özel kaynak/izin ve ürün bilgileri
Git dışında kalan `inputs.local.md` dosyasına yazılır veya kullanıcı mesajından
geliştirici tarafından aktarılır. İzin ve hedef onayı olmadan model deneyi başlamaz.

| Fotoğraf | Gerçek dosya adı | Kaynak / sahibi ve deney kullanım izni | Görünür hedef 1 | Görünür hedef 2 | Görünür hedef 3 | Kullanıcı onayı |
|---|---|---|---|---|---|---|
| F01 | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor |
| F02 | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor |
| F03 | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor | Bekleniyor |

Hedefleri “soldaki altın yaprak LED”, “ortadaki taht” gibi konumuyla belirtin.
Bir çift/setin tek hedef mi, iki bağımsız ürün mü olduğu baştan netleştirilecek.
İlk deneyde fiyat, stok, adet envanteri ve santimetre ölçüsü gerekmiyor.
Bunlar katalog formu aşamasında doğrulanır; bilinmeyenler boş/bilinmiyor kalır.

## Referans kutu ve maske hazırlığı — geliştiricinin işi

1. Geliştirici dosya adını, çözünürlüğü ve dosya özetini kaydeder; F01–F03 ve
   her hedef için P01–P03 kimliklerini verir. Orijinal dosya değiştirilmez.
2. Kullanıcı hedefleri onaylar. Geliştirici orijinal piksel koordinatlarında
   görünür ürünü kapsayan kutuyu çizer; kutu sınır kuralı ve görüntü boyutu
   manifest'te tutulur. İnce ışık/parıltı sınırı ayrıca not edilir.
3. Geliştirici görünür ürün bölgesini elle çizer/düzeltir: ikili PNG maskede
   beyaz ürün, siyah arka plan. Örtülü/çerçeve dışı kısımlar uydurulmaz.
   Alfa/parıltı için gerekiyorsa ayrı yumuşak maske tutulur; ikili IoU ile
   kenar/ışık kalitesi değerlendirmesi birbirine karıştırılmaz.
4. Kullanıcıya fotoğraf üstünde kutu ve renkli maske bindirmesi gösterilir.
   Kullanıcı yalnız “bu ürün doğru / şu bölge eksik/fazla” diye görsel onay verir;
   teknik maske çizmesi veya araç kurması beklenmez. Düzeltmeyi geliştirici yapar.
5. Onaylanan referanslar `reference/` altında sürümlenir ve değerlendirme
   öncesi sabitlenir. Değerlendirilen modelin çıktısı kendi doğruluk referansı
   yapılmaz. Referans hazırlama süresi model başarısı diye raporlanmaz.
6. Modelin kutu/kategori, görünür maske ve RGBA çıktıları ayrı `output/` altında
   tutulur. Kutu/maske IoU, yanlış/eksik hedefler, süre ve insan düzeltme maliyeti
   teslim planındaki eşiklerle raporlanır. Kullanıcı son cutout'un görsel
   doğruluğunu onaylar; geliştirici editörde bağımsız katman testini yapar.

Şu an yalnız hazırlık yapılıyor. Üç fotoğraf ve hedef onayları geldikten sonra
model/lisans seçimi ve ölçülebilir ilk çıkarım deneyi başlayacak.
