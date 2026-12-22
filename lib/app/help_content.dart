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
