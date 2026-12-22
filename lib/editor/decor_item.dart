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

  static final engagementProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect) in const [
      (
        'krem-duz-pileli-fon',
        'Krem düz pileli fon perde',
        'Fon Perde',
        484 / 476,
      ),
      (
        'tek-yana-drapeli-bej-fon',
        'Tek yana drapeli bej fon perde',
        'Fon Perde',
        484 / 477,
      ),
      (
        'fildisi-yumusak-pileli-fon',
        'Fildişi yumuşak pileli fon perde',
        'Fon Perde',
        486 / 475,
      ),
      (
        'adacayi-yesili-fon',
        'Adaçayı yeşili fon perde',
        'Fon Perde',
        480 / 476,
      ),
      ('saten-bej-fon', 'Saten bej fon perde', 'Fon Perde', 476 / 477),
      (
        'pudra-fildisi-drapeli-fon',
        'Pudra ve fildişi drapeli fon perde',
        'Fon Perde',
        485 / 477,
      ),
      (
        'altin-ayakli-sarkan-cicek',
        'Altın ayaklı sarkan çiçek aranjmanı',
        'Çiçek',
        269 / 468,
      ),
      ('yatay-krem-cicek', 'Yatay krem çiçek aranjmanı', 'Çiçek', 550 / 331),
      (
        'halka-beyaz-cicek',
        'Altın halkalı beyaz çiçek aranjmanı',
        'Çiçek',
        487 / 478,
      ),
      ('katli-beyaz-cicek', 'Katlı beyaz çiçek aranjmanı', 'Çiçek', 327 / 484),
      (
        'sarkan-cicek-girlandi',
        'Sarkan beyaz çiçek girlandı',
        'Çiçek',
        574 / 320,
      ),
      (
        'ikili-altin-ayakli-cicek',
        'Altın ayaklı çiçek çifti',
        'Çiçek',
        408 / 474,
      ),
      (
        'fildisi-cicekli-balon-kemeri',
        'Fildişi çiçekli balon kemeri',
        'Balon',
        576 / 492,
      ),
      (
        'yesil-krem-balon-sutunu',
        'Yeşil ve krem balon sütunu',
        'Balon',
        166 / 488,
      ),
      (
        'tek-tas-yuzuk-balon',
        'Tek taş yüzük balon aranjmanı',
        'Balon',
        266 / 461,
      ),
      ('yatay-pampas-balon', 'Yatay pampaslı balon süsü', 'Balon', 615 / 260),
      ('fildisi-balon-buketi', 'Fildişi balon buketi', 'Balon', 206 / 495),
      (
        'yesil-balon-halkasi',
        'Yeşil ve krem balon halkası',
        'Balon',
        534 / 497,
      ),
      ('soz-nisan-led', 'Söz ve Nişan LED yazısı', 'LED', 462 / 382),
      ('yuzuk-cifti-led', 'Yüzük çifti LED', 'LED', 479 / 419),
      ('ince-kemer-led', 'İnce kemer LED', 'LED', 302 / 500),
      ('ikili-led-cubugu', 'İkili ayaklı LED çubuğu', 'LED', 224 / 483),
      ('iyi-ki-sen-led', 'İyi ki Sen LED yazısı', 'LED', 493 / 247),
      ('ayakli-halka-led', 'Ayaklı halka LED', 'LED', 369 / 485),
      (
        'krem-yuvarlak-ikili-koltuk',
        'Krem yuvarlak ikili koltuk',
        'Taht',
        490 / 314,
      ),
      ('bej-kapitoneli-koltuk', 'Bej kapitoneli koltuk', 'Taht', 489 / 298),
      (
        'yuvarlak-sirtli-sandalye-cifti',
        'Yuvarlak sırtlı sandalye çifti',
        'Taht',
        433 / 369,
      ),
      (
        'adacayi-istiridye-koltuk',
        'Adaçayı yeşili istiridye koltuk',
        'Taht',
        495 / 334,
      ),
      ('fildisi-bank-koltuk', 'Fildişi bank koltuk', 'Taht', 503 / 310),
      (
        'bej-kolcakli-sandalye-cifti',
        'Bej kolçaklı sandalye çifti',
        'Taht',
        489 / 327,
      ),
    ])
      DecorItem(
        'engagement-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/engagement_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
      ),
  ]);

  static final brideProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect) in const [
      (
        'beyaz-parlak-saten',
        'Beyaz parlak saten fon perde',
        'Fon Perde',
        487 / 466,
      ),
      (
        'fiyonklu-fildisi-fon',
        'Fiyonklu fildişi fon perde',
        'Fon Perde',
        485 / 469,
      ),
      ('lila-yanli-fon', 'Lila yan perdeli krem fon', 'Fon Perde', 514 / 470),
      (
        'capraz-drapeli-sampanya-fon',
        'Çapraz drapeli şampanya rengi fon',
        'Fon Perde',
        493 / 475,
      ),
      (
        'gumus-isiltili-fon',
        'Gümüş ışıltılı fon perde',
        'Fon Perde',
        489 / 474,
      ),
      ('pudra-pileli-fon', 'Pudra pileli fon perde', 'Fon Perde', 515 / 475),
      (
        'ayakli-beyaz-cicek',
        'Altın ayaklı sarkan beyaz çiçek',
        'Çiçek',
        301 / 468,
      ),
      (
        'yatay-pudra-krem-cicek',
        'Yatay pudra ve krem çiçek aranjmanı',
        'Çiçek',
        619 / 445,
      ),
      ('cicekli-hilal', 'Pudra ve beyaz çiçekli hilal', 'Çiçek', 459 / 470),
      (
        'lila-dalli-cicek',
        'Lila dallı dikey çiçek aranjmanı',
        'Çiçek',
        329 / 501,
      ),
      (
        'beyaz-cicek-girlandi',
        'Sarkıtlı beyaz çiçek girlandı',
        'Çiçek',
        651 / 349,
      ),
      (
        'ikili-ayakli-cicek',
        'Altın ayaklı beyaz çiçek çifti',
        'Çiçek',
        381 / 488,
      ),
      (
        'sampanya-balon-kemeri',
        'Şampanya rengi çiçekli balon kemeri',
        'Balon',
        539 / 494,
      ),
      ('gumus-balon-sutunu', 'Gümüş ve beyaz balon sütunu', 'Balon', 199 / 508),
      ('tek-tas-balon', 'Tek taş yüzük balon aranjmanı', 'Balon', 333 / 497),
      (
        'gumus-fiyonk-balon',
        'Gümüş fiyonklu balon aranjmanı',
        'Balon',
        453 / 394,
      ),
      (
        'gumus-bride-balon',
        'Gümüş Bride yazılı balon aranjmanı',
        'Balon',
        536 / 288,
      ),
      ('pudra-balon-halkasi', 'Pudra tonlu balon halkası', 'Balon', 484 / 455),
      ('bride-to-be-led', 'Bride to Be LED yazısı', 'LED', 496 / 445),
      ('team-bride-led', 'Team Bride LED yazısı', 'LED', 513 / 449),
      ('tek-tas-led', 'Tek taş yüzük LED', 'LED', 356 / 477),
      ('beyaz-fiyonk-led', 'Beyaz fiyonk LED', 'LED', 460 / 422),
      ('altin-kemer-led', 'Altın ışıklı LED kemer', 'LED', 354 / 491),
      ('future-mrs-led', 'Future Mrs LED yazısı', 'LED', 541 / 380),
      (
        'beyaz-istiridye-ikili',
        'Beyaz istiridye ikili koltuk',
        'Taht',
        440 / 353,
      ),
      ('krem-kavisli-ikili', 'Krem kavisli ikili koltuk', 'Taht', 560 / 282),
      (
        'krem-yuksek-sirtli-tekli',
        'Krem yüksek sırtlı tekli koltuk',
        'Taht',
        331 / 452,
      ),
      ('lila-tekli-koltuk', 'Lila tekli koltuk', 'Taht', 390 / 415),
      ('altin-ayakli-krem-bank', 'Altın ayaklı krem bank', 'Taht', 568 / 277),
      (
        'oval-sirtli-sandalye-cifti',
        'Oval sırtlı sandalye çifti',
        'Taht',
        440 / 445,
      ),
    ])
      DecorItem(
        'bride-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/bride_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
      ),
  ]);

  static final birthdayProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect) in const [
      ('gokkusagi-fon', 'Gökkuşağı fon perde', 'Fon Perde', 484 / 463),
      (
        'siyah-altin-payetli-fon',
        'Siyah ve altın payetli fon',
        'Fon Perde',
        484 / 465,
      ),
      (
        'lila-drapeli-beyaz-fon',
        'Lila drapeli beyaz fon',
        'Fon Perde',
        488 / 464,
      ),
      ('mint-sari-fon', 'Mint yeşili ve sarı fon', 'Fon Perde', 483 / 465),
      ('mavi-gumus-fon', 'Mavi ve gümüş fon', 'Fon Perde', 488 / 467),
      ('mercan-krem-fon', 'Mercan ve krem fon', 'Fon Perde', 488 / 464),
      ('gokkusagi-cicek-sutunu', 'Gökkuşağı çiçek sütunu', 'Çiçek', 226 / 501),
      (
        'altin-ayakli-krem-cicek',
        'Altın ayaklı krem çiçek',
        'Çiçek',
        324 / 490,
      ),
      ('lila-cicek-kemeri', 'Lila çiçek kemeri', 'Çiçek', 471 / 491),
      ('aycicegi-aranjmani', 'Dikey ayçiçeği aranjmanı', 'Çiçek', 431 / 493),
      ('mavi-beyaz-ortanca', 'Mavi ve beyaz ortanca', 'Çiçek', 311 / 501),
      (
        'mercan-cicek-girlandi',
        'Mercan tonlu çiçek girlandı',
        'Çiçek',
        613 / 270,
      ),
      (
        'pastel-balon-kemeri',
        'Pastel gökkuşağı balon kemeri',
        'Balon',
        551 / 420,
      ),
      (
        'siyah-altin-balon-sutunu',
        'Siyah ve altın balon sütunu',
        'Balon',
        188 / 459,
      ),
      ('lila-yildiz-balon', 'Gümüş yıldızlı lila balonlar', 'Balon', 418 / 471),
      ('gunes-balon', 'Güneş ve papatya balonları', 'Balon', 502 / 423),
      ('mavi-yildiz-buketi', 'Mavi yıldızlı balon buketi', 'Balon', 288 / 517),
      (
        'seftali-balon-halkasi',
        'Şeftali tonlu balon halkası',
        'Balon',
        488 / 481,
      ),
      ('happy-birthday-led', 'Happy Birthday LED yazısı', 'LED', 497 / 383),
      ('iyi-ki-dogdun-led', 'İyi ki Doğdun LED yazısı', 'LED', 512 / 396),
      ('renkli-pasta-led', 'Renkli pasta LED', 'LED', 435 / 436),
      ('konfeti-led', 'Konfeti LED', 'LED', 426 / 423),
      ('uc-yildiz-led', 'Üç yıldız LED', 'LED', 498 / 433),
      ('make-a-wish-led', 'Make a Wish LED yazısı', 'LED', 470 / 387),
      (
        'lila-istiridye-ikili',
        'Lila istiridye ikili koltuk',
        'Taht',
        491 / 358,
      ),
      (
        'siyah-kapitoneli-tekli',
        'Siyah kapitoneli tekli koltuk',
        'Taht',
        390 / 435,
      ),
      (
        'mint-kavisli-ikili',
        'Mint yeşili kavisli ikili koltuk',
        'Taht',
        579 / 360,
      ),
      (
        'sari-cicek-tekli',
        'Sarı çiçek biçimli tekli koltuk',
        'Taht',
        433 / 450,
      ),
      ('mavi-pileli-tekli', 'Mavi pileli tekli koltuk', 'Taht', 456 / 431),
      ('mercan-ikili', 'Mercan rengi ikili koltuk', 'Taht', 617 / 410),
    ])
      DecorItem(
        'birthday-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/birthday_products/$file.png',
        imageAspectRatio: aspect,
        assetCategory: category,
      ),
  ]);

  static final genderRevealProducts = List<DecorItem>.unmodifiable([
    for (final (file, label, category, aspect) in const [
      (
        'pembe-mavi-pileli-fon',
        'Pembe ve mavi pileli fon',
        'Fon Perde',
        452 / 446,
      ),
      (
        'pastel-yanli-krem-fon',
        'Pastel yan perdeli krem fon',
        'Fon Perde',
        479 / 444,
      ),
      (
        'beyaz-salkimli-bej-fon',
        'Beyaz drapeli bej fon',
        'Fon Perde',
        466 / 440,
      ),
      (
        'lila-mint-pileli-fon',
        'Lila ve mint pileli fon',
        'Fon Perde',
        478 / 434,
      ),
      (
        'cift-fiyonklu-krem-fon',
        'Çift fiyonklu krem fon',
        'Fon Perde',
        478 / 442,
      ),
      (
        'seftali-mavi-drapeli-fon',
        'Şeftali ve mavi drapeli fon',
        'Fon Perde',
        500 / 439,
      ),
      (
        'altin-ayakli-pastel-cicek',
        'Altın ayaklı pastel çiçekler',
        'Çiçek',
        320 / 479,
      ),
      (
        'mavi-dalli-beyaz-cicek',
        'Mavi dallı beyaz çiçek aranjmanı',
        'Çiçek',
        522 / 421,
      ),
      ('pastel-cicek-kemeri', 'Pembe ve mavi çiçek kemeri', 'Çiçek', 479 / 470),
      (
        'pampas-krem-cicek',
        'Pampaslı krem çiçek aranjmanı',
        'Çiçek',
        462 / 483,
      ),
      (
        'sarkitli-pastel-girland',
        'Sarkıtlı pastel çiçek girlandı',
        'Çiçek',
        607 / 223,
      ),
      (
        'ikili-ayakli-pastel-cicek',
        'Altın ayaklı pastel çiçek çifti',
        'Çiçek',
        421 / 485,
      ),
      (
        'pembe-mavi-balon-kemeri',
        'Pembe ve mavi balon kemeri',
        'Balon',
        530 / 467,
      ),
      ('ayicikli-balon-sutunu', 'Ayıcıklı balon sütunu', 'Balon', 215 / 481),
      (
        'soru-isaretli-siyah-balon',
        'Soru işaretli siyah balon',
        'Balon',
        327 / 474,
      ),
      ('bulutlu-balon-hilali', 'Bulutlu balon hilali', 'Balon', 428 / 484),
      (
        'kalpli-ikili-balon-buketi',
        'Kalpli ikili balon buketi',
        'Balon',
        427 / 480,
      ),
      (
        'pastel-balon-halkasi',
        'Altın halkalı pastel balonlar',
        'Balon',
        494 / 475,
      ),
      ('boy-or-girl-led', 'Boy or Girl LED yazısı', 'LED', 434 / 470),
      ('hello-baby-led', 'Hello Baby LED yazısı', 'LED', 490 / 436),
      ('ayicik-led', 'Ayıcık biçimli LED', 'LED', 389 / 467),
      ('mavi-bulut-led', 'Mavi bulut LED', 'LED', 477 / 336),
      (
        'ikili-soru-isareti-led',
        'Pembe ve mavi soru işareti LED',
        'LED',
        411 / 359,
      ),
      ('oh-baby-led', 'Oh Baby LED yazısı', 'LED', 481 / 439),
      (
        'pembe-istiridye-ikili',
        'Pembe istiridye ikili koltuk',
        'Taht',
        483 / 340,
      ),
      ('mavi-kavisli-ikili', 'Mavi kavisli ikili koltuk', 'Taht', 497 / 312),
      ('bej-yuvarlak-ikili', 'Bej yuvarlak ikili koltuk', 'Taht', 500 / 296),
      (
        'pembe-mavi-sandalye-cifti',
        'Pembe ve mavi sandalye çifti',
        'Taht',
        455 / 338,
      ),
      ('krem-bank', 'Krem döşemeli bank', 'Taht', 519 / 239),
      ('mint-tekli', 'Mint yeşili tekli koltuk', 'Taht', 372 / 365),
    ])
      DecorItem(
        'gender-reveal-$file',
        label,
        Icons.inventory_2_outlined,
        assetPath: 'assets/editor/gender_reveal_products/$file.png',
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
