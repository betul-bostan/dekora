# AR görünürlüğü: 4aae073 referansına dönüş

> **Tarihsel deney kaydı.** Bu belge `527e746` sonrasındaki görünürlük
> regresyonunu ayırmak için hazırlanmış baseline kaydıdır. Güncel HEAD
> `ca21ce5` ve görünür kompozisyon daha sonra kullanıcı tarafından görülmüştür;
> buna rağmen aynalama, olay sürelerinin doğru anlamlandırılması ve tam A50 AR
> kabulü tamamlanmış değildir.

Başlangıç: feature/evimde-gor-v1, 527e746, temiz çalışma dizini.
Önceki commitler korunmuştur; main birleştirmesi yapılmamıştır.

## Kanıt ve belirsizlik

- Kullanıcı 4aae073 sürümünde kompozisyonu gördüğünü bildirdi.
- Bu sürümden 527e746'ya editörün PNG üretimi, cache dizini köprüsü,
  paket kilidi ve Android derleme ayarları değişmedi.
- e12f199 çift taraflı malzemeyi tek taraflı yaptı ve node'a 0/pi dönüşü
  ekledi. Ön yüz seçimi yanlışsa tek taraflı pano çizilmez. Bu güçlü bir
  regresyon adayıdır, fakat fiziksel karşılaştırmayla kesinleştirilmedi.
- İlk geçerli hit'i tüketen erken return 955860f'te kaldırılmıştı;
  mevcut arızayı o kaldırılmış koşula bağlamak doğru değildir.
- 527e746 gerçek kompozisyondan önce tek taraflı opak panoyu zorunlu kıldı;
  aynı yön sorununu taşıdığı için bu test tek başına nedeni ayırmadı.
- Eklenti AndroidARView.addNode, loadModelForNode çağrısından hemen sonra
  true döndürür. ModelRenderer.loadGltf daha sonra başka iş kuyruğunda
  çalışır. true, modelin yüklendiği veya ekranda göründüğü anlamına gelmez.

## Bu sürümün kontrollü değişikliği

baseline_panel.dart içindeki glTF üretimi 4aae073 fonksiyonundan alındı:
aynı koordinatlar, UV, üçgen sırası, BLEND malzemesi, çift taraflı çizim,
aynı PNG dosya adı. Node konumu sıfır, ölçeği bir, ek dönüşü yoktur.
İlk geçerli plane hit doğrudan gerçek kompozisyonu yerleştirmeyi dener.
PNG alfa kontrolü, dosyaların diskten okunması ve hata kayıtları korunur.
Node isteği reddedildiğinde yarım node/anchor temizlenir; tekrar denenebilir.

Eklenti modelin ekrana çizildiğini bildirmediğinden görünürlük onayı
korunur. Başarı metni ve rehberin gizlenmesi ancak kullanıcı kompozisyonu
gördüğünü onayladıktan sonra gerçekleşir. Geç yükleme hataları eklentinin
hata bildirimi/logları ve fiziksel kontrol ile değerlendirilmelidir.
DEKORA_AR kayıtları Android Log.i üzerinden release logcat'e gönderilir.

## Fiziksel kabul (henüz tamamlanmadı)

1. Dekor ekleyip Evimde Gör'ü açın, mavi yüzeyin içine bir kez dokunun.
2. Bu sürüm doğrudan gerçek kompozisyonu denemelidir; altın pano yoktur.
3. Görünüyorsa onaylayın; ardından sıfırlayıp tekrar yerleştirin.
4. Görünmüyorsa yeniden dene düğmesini kullanın ve DEKORA_AR ile
   ModelRenderer kayıtlarını inceleyin. API true sonucunu başarı saymayın.

Görünürlük fiziksel olarak geri geldikten sonra aynalama ayrı değişiklik
olarak sınanacaktır. Bu sürümde yazı tekrar aynalı görünebilir. Ön-yüz
kameraya bakışı henüz çözülmüş/doğrulanmış olarak raporlanmamalıdır.
