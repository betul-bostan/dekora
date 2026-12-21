import 'package:flutter/material.dart';

import 'catalog_product.dart';

@immutable
class DecorItem {
  static const curtain = DecorItem(
    'curtain',
    'Bordo Fon Perde',
    Icons.curtains,
    assetPath: 'assets/editor/curtain_scene_burgundy.png',
    imageAspectRatio: 183 / 196,
    sampleCurtain: CurtainSample(
      'Bordo',
      'assets/editor/curtain_thumbnail.png',
      260000,
    ),
  );
  static const sampleCurtains = [
    DecorItem(
      'sample-curtain-black',
      'Siyah Fon Perde',
      Icons.curtains,
      assetPath: 'assets/editor/curtain_scene_black.png',
      imageAspectRatio: 185 / 148,
      sampleCurtain: CurtainSample(
        'Siyah',
        'assets/editor/curtain_black.png',
        280000,
      ),
    ),
    DecorItem(
      'sample-curtain-cream',
      'Krem Fon Perde',
      Icons.curtains,
      assetPath: 'assets/editor/curtain_scene_cream.png',
      imageAspectRatio: 182 / 196,
      sampleCurtain: CurtainSample(
        'Krem',
        'assets/editor/curtain_cream.png',
        240000,
      ),
    ),
    curtain,
    DecorItem(
      'sample-curtain-gold',
      'Altın Fon Perde',
      Icons.curtains,
      assetPath: 'assets/editor/curtain_scene_gold.png',
      imageAspectRatio: 183 / 196,
      sampleCurtain: CurtainSample(
        'Altın',
        'assets/editor/curtain_gold.png',
        320000,
      ),
    ),
  ];
  static const led = DecorItem('led', 'LED', Icons.lightbulb_outline);
  static const throne = DecorItem('throne', 'Taht', Icons.chair_alt_outlined);
  // Appended to preserve the relative order of the existing three layers.
  static const goldenPanel = DecorItem(
    'goldenPanel',
    'Altın pano',
    Icons.view_agenda_outlined,
    assetPath: 'assets/decor/03_altin_pano_first.png',
    imageAspectRatio: 320 / 495,
    attribution: DecorAttribution(
      author: 'Kasyap',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:Wedding_Stage.jpg',
      license: 'CC BY-SA 4.0',
      licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0/',
      changes:
          'SAM ile kutu yönlendirmeli kesit; alfa maskesi ve kenar kırpma. '
          'Yalnız editör deneyi için onaylıdır.',
    ),
  );

  const DecorItem(
    this.name,
    this.label,
    this.icon, {
    this.assetPath,
    this.imageAspectRatio,
    this.attribution,
    this.product,
    this.sampleCurtain,
    this.assetCategory,
  });

  factory DecorItem.catalog(CatalogProduct product) => DecorItem(
    product.id,
    product.name,
    Icons.inventory_2_outlined,
    product: product,
    imageAspectRatio: product.aspectRatio,
  );

  static const values = [curtain, led, throne, goldenPanel];
  static final weddingFlowers = List<DecorItem>.unmodifiable([
    for (final (file, label, aspect) in const [
      ('pedestal', 'Ayaklı beyaz gül', 275 / 472),
      ('hydrangeas', 'Beyaz ortanca', 447 / 250),
      ('arch', 'Beyaz çiçek kemeri', 500 / 466),
      ('orchids', 'Vazolu beyaz orkide', 330 / 455),
      ('table_arrangement', 'Yatay beyaz şakayık', 572 / 200),
      ('calla_lilies', 'Hilal biçimli beyaz kala aranjmanı', 411 / 492),
    ])
      DecorItem(
        'wedding-flower-$file',
        label,
        Icons.local_florist_outlined,
        assetPath: 'assets/editor/wedding_flowers/$file.png',
        imageAspectRatio: aspect,
      ),
  ]);
  static final weddingProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect) in const [
      ('krem-saten-fon', 'Krem saten fon perde', 'Fon Perde', 486 / 468),
      (
        'capraz-drapeli-beyaz-fon',
        'Çapraz drapeli beyaz fon perde',
        'Fon Perde',
        490 / 472,
      ),
      (
        'sampanya-katli-fon',
        'Şampanya rengi katlı fon perde',
        'Fon Perde',
        495 / 471,
      ),
      (
        'beyaz-dikey-pileli-fon',
        'Dikey pileli beyaz fon perde',
        'Fon Perde',
        486 / 477,
      ),
      ('krem-dantelli-fon', 'Krem dantelli fon perde', 'Fon Perde', 490 / 475),
      (
        'altin-cerceveli-beyaz-fon',
        'Altın çerçeveli beyaz fon perde',
        'Fon Perde',
        496 / 475,
      ),
      ('sutunlu-beyaz-gul', 'Sütun üzerinde beyaz gül', 'Çiçek', 334 / 485),
      ('kaseli-beyaz-ortanca', 'Kâsede beyaz ortanca', 'Çiçek', 499 / 297),
      (
        'yesil-yaprakli-beyaz-kemer',
        'Yeşil yapraklı beyaz çiçek kemeri',
        'Çiçek',
        472 / 479,
      ),
      ('beyaz-vazolu-orkide', 'Beyaz vazoda orkide', 'Çiçek', 366 / 494),
      ('kaseli-beyaz-sakayik', 'Kâsede beyaz şakayık', 'Çiçek', 503 / 304),
      (
        'altin-ayakli-kala-hilali',
        'Altın ayaklı kala hilali',
        'Çiçek',
        408 / 491,
      ),
      ('inci-balon-kemeri', 'İnci rengi balon kemeri', 'Balon', 527 / 474),
      (
        'altin-spiralli-balon-sutunu',
        'Altın spiralli balon sütunu',
        'Balon',
        163 / 483,
      ),
      ('inci-balon-buketi', 'İnci rengi balon buketi', 'Balon', 325 / 483),
      (
        'sampanya-balon-hilali',
        'Şampanya rengi balon hilali',
        'Balon',
        457 / 474,
      ),
      (
        'ikili-inci-balon-buketi',
        'İkili inci rengi balon buketi',
        'Balon',
        454 / 474,
      ),
      (
        'altin-halkali-inci-balon',
        'Altın halkada inci rengi balonlar',
        'Balon',
        500 / 482,
      ),
      ('just-married-led', 'Just Married LED yazısı', 'LED', 485 / 344),
      ('cift-kalp-led', 'Çift kalp LED', 'LED', 489 / 399),
      ('altin-isikli-agac', 'Altın ışıklı dekor ağacı', 'LED', 437 / 489),
      ('ikili-altin-fener', 'İkili altın ışıklı fener', 'LED', 376 / 475),
      ('altin-isik-perdesi', 'Altın ışık perdesi', 'LED', 457 / 452),
      ('mutluluga-evet-led', 'Mutluluğa Evet LED yazısı', 'LED', 492 / 306),
      (
        'altin-kapitoneli-ikili-taht',
        'Altın çerçeveli kapitoneli ikili taht',
        'Taht',
        504 / 434,
      ),
      ('gumus-tekli-taht', 'Gümüş çerçeveli tekli taht', 'Taht', 296 / 485),
      ('krem-kavisli-koltuk', 'Krem kavisli koltuk', 'Taht', 514 / 245),
      (
        'altin-uzanma-koltugu',
        'Altın çerçeveli uzanma koltuğu',
        'Taht',
        500 / 383,
      ),
      (
        'ikili-altin-sandalye',
        'Altın çerçeveli sandalye çifti',
        'Taht',
        449 / 454,
      ),
      ('beyaz-istiridye-koltuk', 'Beyaz istiridye koltuk', 'Taht', 510 / 361),
    ])
      DecorItem(
        'wedding-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/wedding_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
      ),
  ]);

  final String name;
  final String label;
  final IconData icon;
  final String? assetPath;
  final double? imageAspectRatio;
  final DecorAttribution? attribution;
  final CatalogProduct? product;
  final CurtainSample? sampleCurtain;
  final String? assetCategory;

  String? get catalogCategory => assetCategory ?? product?.category;

  int? get unitPrice => sampleCurtain?.price ?? product?.price;

  @override
  bool operator ==(Object other) => other is DecorItem && name == other.name;

  @override
  int get hashCode => name.hashCode;
}

@immutable
class CurtainSample {
  const CurtainSample(this.colorName, this.thumbnail, this.price);

  final String colorName;
  final String thumbnail;
  final int price;
}

@immutable
class DecorAttribution {
  const DecorAttribution({
    required this.author,
    required this.sourceUrl,
    required this.license,
    required this.licenseUrl,
    required this.changes,
  });

  final String author;
  final String sourceUrl;
  final String license;
  final String licenseUrl;
  final String changes;
}
