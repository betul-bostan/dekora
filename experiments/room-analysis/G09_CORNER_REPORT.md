# G09 — R04 Salon düzlem deneyi

**Görsel kabul başarısız.** Yalnızca çevrimdışı çalıştırıldı. Servis ve kalite denetimi değişmedi.

```sh
python run_g09_corner.py test-images/R04_Salon.webp output/g09-geometry-v3/R04-analysis output/g09-spectral/R04/automatic.png output/g09-corner/R04
```

Mevcut SegFormer etiketleri ve otomatik kaldırma maskesi kullanıldı. Tavan çizgilerinden iki duvar düzlemi, perde altındaki zemin temasından yaklaşık ufuk kestirildi. İlk örnek halı içeriyordu. Sıcak ahşap tonlarıyla daraltılan örnek alanından 48 × 48 piksellik doku alındı. Spektral sentez iki kaçış yönüne izdüşürüldü. Duvarların çoğu ve zeminin büyük kısmı tahmin edildi.

1000 × 750 çözünürlükte pencere adayı 75.568, dış perde maskesi 98.104 piksel. Kesişim tanım gereği sıfır. Bu ölçüm cam önündeki tülün optik olarak ayrıldığını göstermez.

Mobilya, halı, tablo ve kalın perde kayboldu. Camda tül ve berjerin örttüğü bölümün sınırı, sağ duvarda ton farkı ve solda parke yönü uyuşmazlığı görünüyor. Özgün silme ve pencere çerçevesi tam korunmadı. Duvar kaçış yönleri parke derzlerini tek başına belirlemeye yetmedi.

Çıktılar aynı dizinde comparison.jpg, result.png, window.png, curtain.png, mask.png (yeniden oluşturma alanı) ve result.json. R02 ve R03 çalıştırılmadı.

## İkinci sürüm — yaklaşık boş mekân önizlemesi

Yukarıdaki bulgular ilk deneye aittir. Yeni sonuçlar için aynı komuttaki çıkış dizini olarak `output/g09-corner/R04-v2` kullanıldı.

- SegFormer sınırlarına yakın çizgilerden tavan silmeleri ve köşe kestirildi. Her duvarın aydınlığı sağlam duvar örneklerine uyduruldu. Parke yönü görünür kısa derzlerden, dokusu aynı fotoğraftaki ahşap örneğinden alındı.
- Camın önündeki tül güvenle ayrılamadı. Görünen pencere bölgesi tülle birlikte korundu. Berjerin örttüğü bölüm ve gizli yüzeyler tahminidir.
- R04 için kayıtlı analizle yerel `empty-room-local` çağrısı HTTP 200 ve 1448 × 1086 PNG döndürdü. Yerel karşılaştırma `output/g09-corner/R04-v2/service-comparison.jpg`. Sağ duvardaki yama azaldı. Silmede ton farkı, camın alt kısmında örtülme sınırı ve parkede tekrar görülebiliyor. Sonuç yaklaşık tasarım önizlemesi olarak değerlendirildi. A50 kullanıcı kabulü bekleniyor.
- R02 ve R03 orijinal dosya özetiyle eşleşen analizlerde düzlem sınırı kontrolünü geçmedi. İki fotoğraf için yeni yöntemle görüntü üretilmedi. Genel başarı doğrulanmadı.
- Servis önce mevcut spektral yöntemi çalıştırır. Yalnız pencere çakışması durumunda ikinci yol denenir. Cam desteği, duvar, tavan, parke ve kaldırma alanı denetimleri başarısızsa orijinal fotoğrafa dönüş korunur. Hazır görüntü okunmaz.
