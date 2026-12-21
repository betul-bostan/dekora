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
  final String name;
  final String label;
  final IconData icon;
  final String? assetPath;
  final double? imageAspectRatio;
  final DecorAttribution? attribution;
  final CatalogProduct? product;
  final CurtainSample? sampleCurtain;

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
