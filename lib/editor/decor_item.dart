import 'package:flutter/material.dart';

enum DecorItem {
  curtain('Perde', Icons.curtains),
  led('LED', Icons.lightbulb_outline),
  throne('Taht', Icons.chair_alt_outlined),
  // Appended to preserve the relative order of the existing three layers.
  goldenPanel(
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
    this.label,
    this.icon, {
    this.assetPath,
    this.imageAspectRatio,
    this.attribution,
  });

  final String label;
  final IconData icon;
  final String? assetPath;
  final double? imageAspectRatio;
  final DecorAttribution? attribution;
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
