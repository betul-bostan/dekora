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
    this.estimatedUnitPrice,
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
  static final kinaProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      (
        'pileli-bordo-fon',
        'Pileli bordo fon perde',
        'Fon Perde',
        470 / 368,
        2650,
      ),
      (
        'drapeli-bordo-fon',
        'Drapeli bordo fon perde',
        'Fon Perde',
        458 / 371,
        3750,
      ),
      (
        'altin-islemeli-siyah-fon',
        'Altın işlemeli siyah fon perde',
        'Fon Perde',
        469 / 363,
        3400,
      ),
      (
        'motifli-kirmizi-fon',
        'Altın motifli kırmızı fon perde',
        'Fon Perde',
        475 / 378,
        4150,
      ),
      (
        'bordo-valansli-altin-fon',
        'Bordo valanslı altın fon perde',
        'Fon Perde',
        477 / 380,
        4400,
      ),
      (
        'zumrut-yesili-fon',
        'Zümrüt yeşili fon perde',
        'Fon Perde',
        465 / 376,
        3200,
      ),
      (
        'ayakli-kirmizi-gul',
        'Ayaklı kırmızı gül aranjmanı',
        'Çiçek',
        259 / 487,
        3400,
      ),
      (
        'yatay-kirmizi-gul',
        'Yatay kırmızı gül aranjmanı',
        'Çiçek',
        468 / 208,
        2200,
      ),
      (
        'kirmizi-cicek-kemeri',
        'Kırmızı çiçek kemeri',
        'Çiçek',
        462 / 452,
        5650,
      ),
      (
        'altin-vazolu-gul',
        'Altın vazolu kırmızı gül aranjmanı',
        'Çiçek',
        417 / 440,
        2900,
      ),
      (
        'bordo-krem-masa-cicegi',
        'Bordo ve krem masa çiçeği',
        'Çiçek',
        480 / 180,
        1850,
      ),
      (
        'hilal-cicek',
        'Hilal biçimli kırmızı çiçek aranjmanı',
        'Çiçek',
        454 / 464,
        4300,
      ),
      ('bordo-balon-kemeri', 'Bordo balon kemeri', 'Balon', 477 / 476, 3050),
      (
        'siyah-altin-balon-sutunu',
        'Siyah ve altın balon sütunu',
        'Balon',
        159 / 482,
        1350,
      ),
      (
        'bordo-altin-balon-buketi',
        'Bordo ve altın balon buketi',
        'Balon',
        266 / 487,
        850,
      ),
      (
        'kirmizi-hilal-balon',
        'Kırmızı hilal balon aranjmanı',
        'Balon',
        436 / 474,
        2550,
      ),
      (
        'ikili-balon-buketi',
        'İkili bordo ve altın balon buketi',
        'Balon',
        341 / 482,
        1250,
      ),
      (
        'halka-balon',
        'Altın halkalı balon aranjmanı',
        'Balon',
        472 / 467,
        2950,
      ),
      ('henna-night-led', 'Henna Night LED yazısı', 'LED', 419 / 462, 1450),
      ('yildizli-hilal-led', 'Yıldızlı hilal LED', 'LED', 425 / 460, 1750),
      ('isikli-agac', 'Işıklı dekor ağacı', 'LED', 403 / 464, 2200),
      ('fener-led', 'Fener biçimli LED', 'LED', 237 / 479, 1250),
      ('isik-perdesi', 'LED ışık perdesi', 'LED', 435 / 430, 1900),
      ('kina-gecesi-led', 'Kına Gecesi LED yazısı', 'LED', 424 / 453, 1550),
      ('bordo-ikili-taht', 'Bordo çift sırtlı taht', 'Taht', 447 / 459, 4850),
      ('kirmizi-tekli-taht', 'Kırmızı tekli taht', 'Taht', 287 / 476, 3300),
      (
        'krem-kapitoneli-taht',
        'Krem kapitoneli taht koltuğu',
        'Taht',
        479 / 376,
        4450,
      ),
      ('bordo-uzanma-koltugu', 'Bordo uzanma koltuğu', 'Taht', 475 / 327, 3700),
      ('siyah-ikili-taht', 'Siyah çift sırtlı taht', 'Taht', 444 / 454, 4600),
      (
        'zumrut-tekli-taht',
        'Zümrüt yeşili tekli taht',
        'Taht',
        306 / 481,
        3100,
      ),
    ])
      DecorItem(
        'kina-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/kina_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
      ),
  ]);

  static final weddingProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      ('krem-saten-fon', 'Krem saten fon perde', 'Fon Perde', 486 / 468, 2800),
      (
        'capraz-drapeli-beyaz-fon',
        'Çapraz drapeli beyaz fon perde',
        'Fon Perde',
        490 / 472,
        3900,
      ),
      (
        'sampanya-katli-fon',
        'Şampanya rengi katlı fon perde',
        'Fon Perde',
        495 / 471,
        4350,
      ),
      (
        'beyaz-dikey-pileli-fon',
        'Dikey pileli beyaz fon perde',
        'Fon Perde',
        486 / 477,
        2400,
      ),
      (
        'krem-dantelli-fon',
        'Krem dantelli fon perde',
        'Fon Perde',
        490 / 475,
        3750,
      ),
      (
        'altin-cerceveli-beyaz-fon',
        'Altın çerçeveli beyaz fon perde',
        'Fon Perde',
        496 / 475,
        3250,
      ),
      (
        'sutunlu-beyaz-gul',
        'Sütun üzerinde beyaz gül',
        'Çiçek',
        334 / 485,
        3000,
      ),
      (
        'kaseli-beyaz-ortanca',
        'Kâsede beyaz ortanca',
        'Çiçek',
        499 / 297,
        2100,
      ),
      (
        'yesil-yaprakli-beyaz-kemer',
        'Yeşil yapraklı beyaz çiçek kemeri',
        'Çiçek',
        472 / 479,
        5900,
      ),
      ('beyaz-vazolu-orkide', 'Beyaz vazoda orkide', 'Çiçek', 366 / 494, 1950),
      (
        'kaseli-beyaz-sakayik',
        'Kâsede beyaz şakayık',
        'Çiçek',
        503 / 304,
        2250,
      ),
      (
        'altin-ayakli-kala-hilali',
        'Altın ayaklı kala hilali',
        'Çiçek',
        408 / 491,
        3900,
      ),
      (
        'inci-balon-kemeri',
        'İnci rengi balon kemeri',
        'Balon',
        527 / 474,
        2950,
      ),
      (
        'altin-spiralli-balon-sutunu',
        'Altın spiralli balon sütunu',
        'Balon',
        163 / 483,
        1150,
      ),
      (
        'inci-balon-buketi',
        'İnci rengi balon buketi',
        'Balon',
        325 / 483,
        1000,
      ),
      (
        'sampanya-balon-hilali',
        'Şampanya rengi balon hilali',
        'Balon',
        457 / 474,
        2400,
      ),
      (
        'ikili-inci-balon-buketi',
        'İkili inci rengi balon buketi',
        'Balon',
        454 / 474,
        1450,
      ),
      (
        'altin-halkali-inci-balon',
        'Altın halkada inci rengi balonlar',
        'Balon',
        500 / 482,
        2700,
      ),
      ('just-married-led', 'Just Married LED yazısı', 'LED', 485 / 344, 1550),
      ('cift-kalp-led', 'Çift kalp LED', 'LED', 489 / 399, 1800),
      ('altin-isikli-agac', 'Altın ışıklı dekor ağacı', 'LED', 437 / 489, 2400),
      ('ikili-altin-fener', 'İkili altın ışıklı fener', 'LED', 376 / 475, 1300),
      ('altin-isik-perdesi', 'Altın ışık perdesi', 'LED', 457 / 452, 1900),
      (
        'mutluluga-evet-led',
        'Mutluluğa Evet LED yazısı',
        'LED',
        492 / 306,
        1750,
      ),
      (
        'altin-kapitoneli-ikili-taht',
        'Altın çerçeveli kapitoneli ikili taht',
        'Taht',
        504 / 434,
        4550,
      ),
      (
        'gumus-tekli-taht',
        'Gümüş çerçeveli tekli taht',
        'Taht',
        296 / 485,
        3450,
      ),
      ('krem-kavisli-koltuk', 'Krem kavisli koltuk', 'Taht', 514 / 245, 2800),
      (
        'altin-uzanma-koltugu',
        'Altın çerçeveli uzanma koltuğu',
        'Taht',
        500 / 383,
        3800,
      ),
      (
        'ikili-altin-sandalye',
        'Altın çerçeveli sandalye çifti',
        'Taht',
        449 / 454,
        3150,
      ),
      (
        'beyaz-istiridye-koltuk',
        'Beyaz istiridye koltuk',
        'Taht',
        510 / 361,
        3000,
      ),
    ])
      DecorItem(
        'wedding-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/wedding_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
      ),
  ]);

  static final engagementProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      (
        'krem-duz-pileli-fon',
        'Krem düz pileli fon perde',
        'Fon Perde',
        484 / 476,
        2250,
      ),
      (
        'tek-yana-drapeli-bej-fon',
        'Tek yana drapeli bej fon perde',
        'Fon Perde',
        484 / 477,
        3100,
      ),
      (
        'fildisi-yumusak-pileli-fon',
        'Fildişi yumuşak pileli fon perde',
        'Fon Perde',
        486 / 475,
        2550,
      ),
      (
        'adacayi-yesili-fon',
        'Adaçayı yeşili fon perde',
        'Fon Perde',
        480 / 476,
        2850,
      ),
      ('saten-bej-fon', 'Saten bej fon perde', 'Fon Perde', 476 / 477, 3050),
      (
        'pudra-fildisi-drapeli-fon',
        'Pudra ve fildişi drapeli fon perde',
        'Fon Perde',
        485 / 477,
        3850,
      ),
      (
        'altin-ayakli-sarkan-cicek',
        'Altın ayaklı sarkan çiçek aranjmanı',
        'Çiçek',
        269 / 468,
        2850,
      ),
      (
        'yatay-krem-cicek',
        'Yatay krem çiçek aranjmanı',
        'Çiçek',
        550 / 331,
        2300,
      ),
      (
        'halka-beyaz-cicek',
        'Altın halkalı beyaz çiçek aranjmanı',
        'Çiçek',
        487 / 478,
        4050,
      ),
      (
        'katli-beyaz-cicek',
        'Katlı beyaz çiçek aranjmanı',
        'Çiçek',
        327 / 484,
        3350,
      ),
      (
        'sarkan-cicek-girlandi',
        'Sarkan beyaz çiçek girlandı',
        'Çiçek',
        574 / 320,
        3650,
      ),
      (
        'ikili-altin-ayakli-cicek',
        'Altın ayaklı çiçek çifti',
        'Çiçek',
        408 / 474,
        4450,
      ),
      (
        'fildisi-cicekli-balon-kemeri',
        'Fildişi çiçekli balon kemeri',
        'Balon',
        576 / 492,
        3200,
      ),
      (
        'yesil-krem-balon-sutunu',
        'Yeşil ve krem balon sütunu',
        'Balon',
        166 / 488,
        1100,
      ),
      (
        'tek-tas-yuzuk-balon',
        'Tek taş yüzük balon aranjmanı',
        'Balon',
        266 / 461,
        2000,
      ),
      (
        'yatay-pampas-balon',
        'Yatay pampaslı balon süsü',
        'Balon',
        615 / 260,
        2150,
      ),
      ('fildisi-balon-buketi', 'Fildişi balon buketi', 'Balon', 206 / 495, 750),
      (
        'yesil-balon-halkasi',
        'Yeşil ve krem balon halkası',
        'Balon',
        534 / 497,
        2750,
      ),
      ('soz-nisan-led', 'Söz ve Nişan LED yazısı', 'LED', 462 / 382, 1650),
      ('yuzuk-cifti-led', 'Yüzük çifti LED', 'LED', 479 / 419, 1800),
      ('ince-kemer-led', 'İnce kemer LED', 'LED', 302 / 500, 1450),
      ('ikili-led-cubugu', 'İkili ayaklı LED çubuğu', 'LED', 224 / 483, 1100),
      ('iyi-ki-sen-led', 'İyi ki Sen LED yazısı', 'LED', 493 / 247, 1300),
      ('ayakli-halka-led', 'Ayaklı halka LED', 'LED', 369 / 485, 1500),
      (
        'krem-yuvarlak-ikili-koltuk',
        'Krem yuvarlak ikili koltuk',
        'Taht',
        490 / 314,
        2450,
      ),
      (
        'bej-kapitoneli-koltuk',
        'Bej kapitoneli koltuk',
        'Taht',
        489 / 298,
        3300,
      ),
      (
        'yuvarlak-sirtli-sandalye-cifti',
        'Yuvarlak sırtlı sandalye çifti',
        'Taht',
        433 / 369,
        2350,
      ),
      (
        'adacayi-istiridye-koltuk',
        'Adaçayı yeşili istiridye koltuk',
        'Taht',
        495 / 334,
        2800,
      ),
      ('fildisi-bank-koltuk', 'Fildişi bank koltuk', 'Taht', 503 / 310, 2700),
      (
        'bej-kolcakli-sandalye-cifti',
        'Bej kolçaklı sandalye çifti',
        'Taht',
        489 / 327,
        2250,
      ),
    ])
      DecorItem(
        'engagement-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/engagement_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
      ),
  ]);

  static final brideProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      (
        'beyaz-parlak-saten',
        'Beyaz parlak saten fon perde',
        'Fon Perde',
        487 / 466,
        2700,
      ),
      (
        'fiyonklu-fildisi-fon',
        'Fiyonklu fildişi fon perde',
        'Fon Perde',
        485 / 469,
        3700,
      ),
      (
        'lila-yanli-fon',
        'Lila yan perdeli krem fon',
        'Fon Perde',
        514 / 470,
        3250,
      ),
      (
        'capraz-drapeli-sampanya-fon',
        'Çapraz drapeli şampanya rengi fon',
        'Fon Perde',
        493 / 475,
        3550,
      ),
      (
        'gumus-isiltili-fon',
        'Gümüş ışıltılı fon perde',
        'Fon Perde',
        489 / 474,
        4000,
      ),
      (
        'pudra-pileli-fon',
        'Pudra pileli fon perde',
        'Fon Perde',
        515 / 475,
        2600,
      ),
      (
        'ayakli-beyaz-cicek',
        'Altın ayaklı sarkan beyaz çiçek',
        'Çiçek',
        301 / 468,
        2850,
      ),
      (
        'yatay-pudra-krem-cicek',
        'Yatay pudra ve krem çiçek aranjmanı',
        'Çiçek',
        619 / 445,
        2450,
      ),
      (
        'cicekli-hilal',
        'Pudra ve beyaz çiçekli hilal',
        'Çiçek',
        459 / 470,
        4100,
      ),
      (
        'lila-dalli-cicek',
        'Lila dallı dikey çiçek aranjmanı',
        'Çiçek',
        329 / 501,
        3100,
      ),
      (
        'beyaz-cicek-girlandi',
        'Sarkıtlı beyaz çiçek girlandı',
        'Çiçek',
        651 / 349,
        3500,
      ),
      (
        'ikili-ayakli-cicek',
        'Altın ayaklı beyaz çiçek çifti',
        'Çiçek',
        381 / 488,
        4350,
      ),
      (
        'sampanya-balon-kemeri',
        'Şampanya rengi çiçekli balon kemeri',
        'Balon',
        539 / 494,
        3100,
      ),
      (
        'gumus-balon-sutunu',
        'Gümüş ve beyaz balon sütunu',
        'Balon',
        199 / 508,
        1200,
      ),
      (
        'tek-tas-balon',
        'Tek taş yüzük balon aranjmanı',
        'Balon',
        333 / 497,
        2100,
      ),
      (
        'gumus-fiyonk-balon',
        'Gümüş fiyonklu balon aranjmanı',
        'Balon',
        453 / 394,
        1900,
      ),
      (
        'gumus-bride-balon',
        'Gümüş Bride yazılı balon aranjmanı',
        'Balon',
        536 / 288,
        2050,
      ),
      (
        'pudra-balon-halkasi',
        'Pudra tonlu balon halkası',
        'Balon',
        484 / 455,
        2600,
      ),
      ('bride-to-be-led', 'Bride to Be LED yazısı', 'LED', 496 / 445, 1750),
      ('team-bride-led', 'Team Bride LED yazısı', 'LED', 513 / 449, 1700),
      ('tek-tas-led', 'Tek taş yüzük LED', 'LED', 356 / 477, 1550),
      ('beyaz-fiyonk-led', 'Beyaz fiyonk LED', 'LED', 460 / 422, 1450),
      ('altin-kemer-led', 'Altın ışıklı LED kemer', 'LED', 354 / 491, 1500),
      ('future-mrs-led', 'Future Mrs LED yazısı', 'LED', 541 / 380, 1650),
      (
        'beyaz-istiridye-ikili',
        'Beyaz istiridye ikili koltuk',
        'Taht',
        440 / 353,
        2800,
      ),
      (
        'krem-kavisli-ikili',
        'Krem kavisli ikili koltuk',
        'Taht',
        560 / 282,
        2600,
      ),
      (
        'krem-yuksek-sirtli-tekli',
        'Krem yüksek sırtlı tekli koltuk',
        'Taht',
        331 / 452,
        2200,
      ),
      ('lila-tekli-koltuk', 'Lila tekli koltuk', 'Taht', 390 / 415, 1950),
      (
        'altin-ayakli-krem-bank',
        'Altın ayaklı krem bank',
        'Taht',
        568 / 277,
        1850,
      ),
      (
        'oval-sirtli-sandalye-cifti',
        'Oval sırtlı sandalye çifti',
        'Taht',
        440 / 445,
        2150,
      ),
    ])
      DecorItem(
        'bride-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/bride_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
      ),
  ]);

  static final birthdayProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      ('gokkusagi-fon', 'Gökkuşağı fon perde', 'Fon Perde', 484 / 463, 3200),
      (
        'siyah-altin-payetli-fon',
        'Siyah ve altın payetli fon',
        'Fon Perde',
        484 / 465,
        4250,
      ),
      (
        'lila-drapeli-beyaz-fon',
        'Lila drapeli beyaz fon',
        'Fon Perde',
        488 / 464,
        3350,
      ),
      (
        'mint-sari-fon',
        'Mint yeşili ve sarı fon',
        'Fon Perde',
        483 / 465,
        2500,
      ),
      ('mavi-gumus-fon', 'Mavi ve gümüş fon', 'Fon Perde', 488 / 467, 3950),
      ('mercan-krem-fon', 'Mercan ve krem fon', 'Fon Perde', 488 / 464, 2850),
      (
        'gokkusagi-cicek-sutunu',
        'Gökkuşağı çiçek sütunu',
        'Çiçek',
        226 / 501,
        2600,
      ),
      (
        'altin-ayakli-krem-cicek',
        'Altın ayaklı krem çiçek',
        'Çiçek',
        324 / 490,
        2850,
      ),
      ('lila-cicek-kemeri', 'Lila çiçek kemeri', 'Çiçek', 471 / 491, 5200),
      (
        'aycicegi-aranjmani',
        'Dikey ayçiçeği aranjmanı',
        'Çiçek',
        431 / 493,
        2250,
      ),
      ('mavi-beyaz-ortanca', 'Mavi ve beyaz ortanca', 'Çiçek', 311 / 501, 2400),
      (
        'mercan-cicek-girlandi',
        'Mercan tonlu çiçek girlandı',
        'Çiçek',
        613 / 270,
        3350,
      ),
      (
        'pastel-balon-kemeri',
        'Pastel gökkuşağı balon kemeri',
        'Balon',
        551 / 420,
        2850,
      ),
      (
        'siyah-altin-balon-sutunu',
        'Siyah ve altın balon sütunu',
        'Balon',
        188 / 459,
        1300,
      ),
      (
        'lila-yildiz-balon',
        'Gümüş yıldızlı lila balonlar',
        'Balon',
        418 / 471,
        2050,
      ),
      ('gunes-balon', 'Güneş ve papatya balonları', 'Balon', 502 / 423, 1800),
      (
        'mavi-yildiz-buketi',
        'Mavi yıldızlı balon buketi',
        'Balon',
        288 / 517,
        1100,
      ),
      (
        'seftali-balon-halkasi',
        'Şeftali tonlu balon halkası',
        'Balon',
        488 / 481,
        2700,
      ),
      (
        'happy-birthday-led',
        'Happy Birthday LED yazısı',
        'LED',
        497 / 383,
        1600,
      ),
      ('iyi-ki-dogdun-led', 'İyi ki Doğdun LED yazısı', 'LED', 512 / 396, 1650),
      ('renkli-pasta-led', 'Renkli pasta LED', 'LED', 435 / 436, 2250),
      ('konfeti-led', 'Konfeti LED', 'LED', 426 / 423, 1550),
      ('uc-yildiz-led', 'Üç yıldız LED', 'LED', 498 / 433, 1700),
      ('make-a-wish-led', 'Make a Wish LED yazısı', 'LED', 470 / 387, 1450),
      (
        'lila-istiridye-ikili',
        'Lila istiridye ikili koltuk',
        'Taht',
        491 / 358,
        2800,
      ),
      (
        'siyah-kapitoneli-tekli',
        'Siyah kapitoneli tekli koltuk',
        'Taht',
        390 / 435,
        2550,
      ),
      (
        'mint-kavisli-ikili',
        'Mint yeşili kavisli ikili koltuk',
        'Taht',
        579 / 360,
        2750,
      ),
      (
        'sari-cicek-tekli',
        'Sarı çiçek biçimli tekli koltuk',
        'Taht',
        433 / 450,
        1900,
      ),
      (
        'mavi-pileli-tekli',
        'Mavi pileli tekli koltuk',
        'Taht',
        456 / 431,
        2100,
      ),
      ('mercan-ikili', 'Mercan rengi ikili koltuk', 'Taht', 617 / 410, 3000),
    ])
      DecorItem(
        'birthday-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/birthday_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
      ),
  ]);

  static final genderRevealProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect, lira) in const [
      (
        'pembe-mavi-pileli-fon',
        'Pembe ve mavi pileli fon',
        'Fon Perde',
        452 / 446,
        2800,
      ),
      (
        'pastel-yanli-krem-fon',
        'Pastel yan perdeli krem fon',
        'Fon Perde',
        479 / 444,
        3250,
      ),
      (
        'beyaz-salkimli-bej-fon',
        'Beyaz drapeli bej fon',
        'Fon Perde',
        466 / 440,
        3450,
      ),
      (
        'lila-mint-pileli-fon',
        'Lila ve mint pileli fon',
        'Fon Perde',
        478 / 434,
        2550,
      ),
      (
        'cift-fiyonklu-krem-fon',
        'Çift fiyonklu krem fon',
        'Fon Perde',
        478 / 442,
        3650,
      ),
      (
        'seftali-mavi-drapeli-fon',
        'Şeftali ve mavi drapeli fon',
        'Fon Perde',
        500 / 439,
        3850,
      ),
      (
        'altin-ayakli-pastel-cicek',
        'Altın ayaklı pastel çiçekler',
        'Çiçek',
        320 / 479,
        2800,
      ),
      (
        'mavi-dalli-beyaz-cicek',
        'Mavi dallı beyaz çiçek aranjmanı',
        'Çiçek',
        522 / 421,
        2650,
      ),
      (
        'pastel-cicek-kemeri',
        'Pembe ve mavi çiçek kemeri',
        'Çiçek',
        479 / 470,
        5450,
      ),
      (
        'pampas-krem-cicek',
        'Pampaslı krem çiçek aranjmanı',
        'Çiçek',
        462 / 483,
        2500,
      ),
      (
        'sarkitli-pastel-girland',
        'Sarkıtlı pastel çiçek girlandı',
        'Çiçek',
        607 / 223,
        3350,
      ),
      (
        'ikili-ayakli-pastel-cicek',
        'Altın ayaklı pastel çiçek çifti',
        'Çiçek',
        421 / 485,
        4200,
      ),
      (
        'pembe-mavi-balon-kemeri',
        'Pembe ve mavi balon kemeri',
        'Balon',
        530 / 467,
        2850,
      ),
      (
        'ayicikli-balon-sutunu',
        'Ayıcıklı balon sütunu',
        'Balon',
        215 / 481,
        1550,
      ),
      (
        'soru-isaretli-siyah-balon',
        'Soru işaretli siyah balon',
        'Balon',
        327 / 474,
        1050,
      ),
      (
        'bulutlu-balon-hilali',
        'Bulutlu balon hilali',
        'Balon',
        428 / 484,
        2200,
      ),
      (
        'kalpli-ikili-balon-buketi',
        'Kalpli ikili balon buketi',
        'Balon',
        427 / 480,
        1400,
      ),
      (
        'pastel-balon-halkasi',
        'Altın halkalı pastel balonlar',
        'Balon',
        494 / 475,
        2600,
      ),
      ('boy-or-girl-led', 'Boy or Girl LED yazısı', 'LED', 434 / 470, 1850),
      ('hello-baby-led', 'Hello Baby LED yazısı', 'LED', 490 / 436, 1500),
      ('ayicik-led', 'Ayıcık biçimli LED', 'LED', 389 / 467, 1750),
      ('mavi-bulut-led', 'Mavi bulut LED', 'LED', 477 / 336, 1350),
      (
        'ikili-soru-isareti-led',
        'Pembe ve mavi soru işareti LED',
        'LED',
        411 / 359,
        1450,
      ),
      ('oh-baby-led', 'Oh Baby LED yazısı', 'LED', 481 / 439, 1550),
      (
        'pembe-istiridye-ikili',
        'Pembe istiridye ikili koltuk',
        'Taht',
        483 / 340,
        2750,
      ),
      (
        'mavi-kavisli-ikili',
        'Mavi kavisli ikili koltuk',
        'Taht',
        497 / 312,
        2600,
      ),
      (
        'bej-yuvarlak-ikili',
        'Bej yuvarlak ikili koltuk',
        'Taht',
        500 / 296,
        2550,
      ),
      (
        'pembe-mavi-sandalye-cifti',
        'Pembe ve mavi sandalye çifti',
        'Taht',
        455 / 338,
        2350,
      ),
      ('krem-bank', 'Krem döşemeli bank', 'Taht', 519 / 239, 1700),
      ('mint-tekli', 'Mint yeşili tekli koltuk', 'Taht', 372 / 365, 1950),
    ])
      DecorItem(
        'gender-reveal-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/gender_reveal_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
        estimatedUnitPrice: lira * 100,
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
  final int? estimatedUnitPrice;

  bool get hasEstimatedPrice => estimatedUnitPrice != null;

  String? get catalogCategory => assetCategory ?? product?.category;

  int? get unitPrice =>
      product?.price ?? estimatedUnitPrice ?? sampleCurtain?.price;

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
