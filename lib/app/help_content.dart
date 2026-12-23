import 'package:flutter/material.dart';

import 'dekora_app.dart';

const usageGuideSections = <Widget>[
  _GuideCard(
    title: 'Müşteri olarak başla',
    paragraphs: [
      'Rol Seçimi → Müşteri → Keşfet. Etkinliğini seç ve düzenleyicide katalogdan ürün ekle.',
      'Oda fotoğrafı için Mekânını Ekle sekmesini kullan. Sonucu inceleyip Bu Mekânla Tasarla ile devam et.',
      'Kaydet ile tasarımına ad ver. Tasarımlarım sekmesinden düzenlemeye dön. Tasarım Özeti’nde ürünleri ve toplamı gör, gerekirse Talep Paketini Paylaş.',
    ],
  ),
  _GuideCard(
    title: 'Organizatör olarak başla',
    paragraphs: [
      'Rol Seçimi → Organizatör → Katalog → Fotoğraftan Ürün Ekle. Fotoğraf ve etkinlik seçip Parçaları Bul’a dokun.',
      'Bulunan Parçalar’da adayları kontrol et. Seçilenleri Onayla ile Ürün Bilgileri’ne geç. Ürün adı, kategori, ölçü, fiyat, stok ve renkleri kontrol edip Kataloğa Ekle’ye dokun.',
      'Katalog Paketini Paylaş ile firma kataloğunu aktar. Müşterinin gönderdiği paketi Talepler → Talep Paketi İçe Aktar yolundan aç.',
    ],
  ),
  _GuideCard(
    title: 'SegFormer · Duvar ve zemin',
    path: 'Müşteri → Mekânını Ekle → Mekânı Analiz Et',
    paragraphs: [
      'SegFormer fotoğrafı piksel piksel sınıflandırır. DEKORA bu sınıflardan duvar ve zemin maskelerini çıkarır.',
      'Galeriden fotoğraf seç veya kamera ile çek. Mekân Analizi’nde Duvar ve Zemin düğmeleriyle maskeleri incele. Bu Mekânla Tasarla ile editöre geç.',
      'Yerel analiz servisi açık olmalı. Gölgeler ve eşya arkasında kalan alanlar sonucu etkileyebilir. Santimetre ölçüsü için mekânı ölç.',
    ],
  ),
  _GuideCard(
    title: 'YOLO · Eşya tespiti',
    path: 'Müşteri → Mekânını Ekle → Mekân Analizi',
    paragraphs: [
      'YOLO fotoğraftaki tanıdığı nesneleri kutularla işaretler. DEKORA koltuk, sandalye ve masa gibi tespitleri Eşyalar katmanında gösterir.',
      'Eşyalar düğmesiyle kutuları incele. Yanlış kutuları Sonucu Düzelt’ten çıkarabilirsin.',
      'Model bazı eşyaları kaçırabilir veya yanlış sınıflandırabilir. Kutular fotoğraf üzerindeki yaklaşık konumu gösterir.',
    ],
  ),
  _GuideCard(
    title: 'SAM · Ürün kesiti',
    path: 'Organizatör → Katalog → Fotoğraftan Ürün Ekle → Parçaları Bul',
    paragraphs: [
      'SAM, bir fotoğraftaki parçanın sınırlarını maskeleyerek saydam arka planlı bir kesit oluşturur. DEKORA bunu katalog görselini hazırlamak için kullanır.',
      'Adayları görüntüle. Eksik parça için Parça Ekle’yi kullan. Kesiti ve kategoriyi kontrol edip Seçilenleri Onayla’ya dokun.',
      'İnce ayrıntılar kesitte eksik kalabilir. Adayın doğru ürünü ve kategoriyi temsil ettiğini kaydetmeden önce kontrol et.',
    ],
  ),
  _GuideCard(
    title: '2D yerleştirme ve katmanlar',
    path: 'Müşteri → Keşfet → etkinlik → Organizasyonunu Tasarla',
    paragraphs: [
      '2D editör, dekor görsellerini oda arka planı üzerinde ayrı katmanlar hâlinde çizer. Fon perde LED’in arkasında, taht LED’in önünde çizilir.',
      'Karttan ürünü ekle, sahnede sürükle ve Boyut kaydırıcısıyla görsel ölçeğini değiştir. Kaydırıcı görselin en-boy oranını korur.',
      'Boyut bölümünde varsa ürünün cm ölçüsü ayrıca görünür. Sahnedeki ölçek fotoğraf perspektifine bağlıdır. Fiziksel yerleşim için mekânı ölç.',
    ],
  ),
  _GuideCard(
    title: 'Renk değiştirme',
    path: 'Organizasyonunu Tasarla → ürün seç → Renk',
    paragraphs: [
      'Renk dönüşümü seçili görsele uygulanır. Kaynaktaki açık ve koyu farkları kullanıldığı için kumaş kıvrımları ve gölgeler görünür kalır.',
      'Rengi önizle, sonucu Rengi Uygula ile editöre aktar veya Vazgeç ile önceki renge dön. Mekân analizinde maske bulunmuşsa fotoğraftaki perdeyi de seçebilirsin.',
      'Önizleme, kaynak ışığına ve maske sınırına bağlıdır. Kiralamadan önce renk tonunu firmayla teyit et.',
    ],
  ),
  _GuideCard(
    title: 'ARCore · Evimde Gör',
    path: 'Organizasyonunu Tasarla → Evimde Gör → AR',
    paragraphs: [
      'ARCore, kamera görüntüsünde bir yüzey algılar. DEKORA dekor kompozisyonunu yüzeydeki bir sabitleme noktasına, yani anchor’a bağlar. Telefon hareket ederken görünüm bu noktayı izler.',
      'Işıklı bir ortamda kamerayı zemine doğru yavaşça hareket ettir. Rehber görünürken zemine dokun. Dekor yerleşince Görünümü Kaydet’i kullanabilir, Sıfırla ile yeniden yerleştirebilirsin.',
      'AR için uyumlu Android cihaz, kamera izni ve takip edilebilir bir yüzey gerekir. Dekor burada 2D bir kompozisyon olarak görünür ve ölçeği yaklaşık kalır.',
    ],
  ),
  _GuideCard(
    title: 'Bütçe ve alan uyumu',
    path: 'Organizasyonunu Tasarla → Akıllı Öneriler',
    paragraphs: [
      'Bütçe hesabı birim fiyatı adetle çarpar. Alan kontrolü ürün genişliklerini toplar ve ürün yüksekliklerini girilen alanla karşılaştırır.',
      'Alan genişliği ve yüksekliğini cm olarak, bütçeyi TL olarak gir. Uygun bir değişiklik önerildiğinde Öneriyi Uygula’ya dokun.',
      'Varsayılan ürünlerin fiyat ve ölçüleri tahminidir. Alan hesabı ürünleri yan yana varsayar. Kurulum öncesi gerçek ölçüleri ve firma teklifini kontrol et.',
    ],
  ),
  _GuideCard(
    title: 'Kalıcı tasarım kaydı',
    path: 'Organizasyonunu Tasarla → Kaydet · Tasarımlarım → Düzenle',
    paragraphs: [
      'DEKORA tasarımın ürünlerini, konumlarını, boyutlarını, renklerini, adetlerini ve katman sırasını cihazda bir kayıt dosyasına yazar.',
      'İlk kayıtta ad ver. Düzenle ile açtığın tasarımda Kaydet’e basınca aynı kayıt güncellenir.',
      'Kayıt cihazda kalır. Tasarım Özeti’ndeki Talep Paketini Paylaş seçeneğiyle firmaya ayrı bir paket gönderebilirsin.',
    ],
  ),
];

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.title, required this.paragraphs, this.path});

  final String title;
  final List<String> paragraphs;
  final String? path;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: const Color(0xfffcf7ef),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Color(0xffdbc7aa)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: DekoraApp.burgundy,
              fontFamily: 'serif',
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (path case final route?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                route,
                style: const TextStyle(
                  color: DekoraApp.burgundy,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          for (final paragraph in paragraphs)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                paragraph,
                style: const TextStyle(
                  color: Color(0xff372b2a),
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

const organizerGuideSections = <Widget>[
  _GuideCard(
    title: 'Firma kataloğunu yönet',
    path: 'Organizatör → Katalog',
    paragraphs: [
      'Etkinlik filtreleriyle ürünleri daralt. Kartlarda ürün görseli, fiyat, stok ve renkleri kontrol et. Kalem simgesi mevcut ürünü açar.',
    ],
  ),
  _GuideCard(
    title: 'Fotoğraftan ürün oluştur',
    path: 'Katalog → Fotoğraftan Ürün Ekle',
    paragraphs: [
      'Organizasyon fotoğrafını seç, etkinliği belirt ve Parçaları Bul’a dokun. Bulunan Parçalar’da kullanacağın kesitleri işaretle ve Seçilenleri Onayla ile ilerle.',
    ],
  ),
  _GuideCard(
    title: 'SAM ile dekoru ayır',
    path: 'Organizasyon Fotoğrafı → Parçaları Bul',
    paragraphs: [
      'Yerel servis nesne tespitlerini SAM için rehber olarak kullanır. SAM parçanın sınırını maskeleyip şeffaf arka planlı PNG kesiti hazırlar. Kesit ve kategori önerilerini kaydetmeden önce kontrol et.',
    ],
  ),
  _GuideCard(
    title: 'Adayları elle düzelt',
    path: 'Bulunan Parçalar → Düzenle / Parça Ekle',
    paragraphs: [
      'Mevcut aday için Düzenle’ye, eksik aday için Parça Ekle’ye dokun. Fotoğraf üzerinde alanı çizip kesiti yeniden üret. Yanlış adayın işaretini kaldır ve gerekirse kategoriyi seç.',
    ],
  ),
  _GuideCard(
    title: 'Ürün bilgilerini gir',
    path: 'Bulunan Parçalar → Seçilenleri Onayla → Ürün Bilgileri',
    paragraphs: [
      'Ürün adını ve kategoriyi kontrol et. Genişlik ve yüksekliği cm olarak, birim kiralama bedelini TL olarak gir. Stok adedini yaz ve geçerli renkleri seç.',
    ],
  ),
  _GuideCard(
    title: 'Ürünü kaydet ve düzenle',
    path: 'Ürün Bilgileri → Kataloğa Ekle',
    paragraphs: [
      'Kataloğa Ekle yeni ürünü kaydeder. Katalogdaki kalem simgesiyle ürünü aç ve Değişiklikleri Kaydet ile aynı kaydı güncelle.',
      'Ürün silme şu anda desteklenmiyor. Stok adedini sıfır yaparak ürünün müşteri editöründe sunulmasını önleyebilirsin.',
    ],
  ),
  _GuideCard(
    title: 'Müşteri taleplerini görüntüle',
    path: 'Talepler → Talep Paketi İçe Aktar',
    paragraphs: [
      'Müşterinin gönderdiği talep paketini seç. Talep kartındaki tasarım önizlemesini, etkinliği, ürünleri, adedi ve toplamı incele.',
    ],
  ),
  _GuideCard(
    title: 'Katalog ve talep paketleri',
    path: 'Katalog → Katalog Paketini Paylaş / Katalog Paketi İçe Aktar',
    paragraphs: [
      'Katalog paketi ürün görsellerini ve firma ürün bilgilerini taşır. Talep paketi müşterinin Tasarım Özeti’nden gönderdiği tasarım ve ürün seçimlerini taşır. Paketi türüne uygun düğmeyle aç.',
    ],
  ),
  _GuideCard(
    title: 'Kalıcı veri saklama',
    paragraphs: [
      'Katalog, talepler ve profil uygulamanın cihazdaki özel dizininde ayrı JSON dosyaları olarak saklanır. Kaydetme sırasında geçici dosya tamamlanınca ana kayıt güncellenir. Kayıtlar uygulama yeniden açıldığında okunur.',
    ],
  ),
  _GuideCard(
    title: 'Kaynaklar ve lisanslar',
    paragraphs: [
      'Altın pano deney kesiti: Kasyap, Wikimedia Commons, CC BY-SA 4.0.',
      'commons.wikimedia.org/wiki/File:Wedding_Stage.jpg',
      'creativecommons.org/licenses/by-sa/4.0/',
      'SAM ViT-B: Apache 2.0. SegFormer ADE20K: NVIDIA checkpoint koşulları.',
      'YOLO11 ve Ultralytics: AGPL-3.0 veya Enterprise lisansı. Ticari dağıtım öncesi lisansı doğrula.',
      'İçe aktarılan fotoğraf ve ürünlerin hakları kendi kaynaklarına tabidir.',
    ],
  ),
];
