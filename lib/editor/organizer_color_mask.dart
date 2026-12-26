import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'decor_item.dart';

/// Eski ve yeni katalog kayıtları aynı SAM kesitinden bölge maskesi çıkarır.
class OrganizerColorMask {
  static final _cache = Expando<Map<String, Future<OrganizerColorMask?>>>(
    'Organizatör renk bölgeleri',
  );

  OrganizerColorMask(this.width, this.height, this.rgba);

  final int width;
  final int height;
  final Uint8List rgba;

  static Future<OrganizerColorMask?> load(DecorItem item) {
    final product = item.product!;
    final entries = _cache[product.png] ??= {};
    return entries.putIfAbsent(
      product.category,
      () => _prepare(product.png, product.category),
    );
  }

  static Future<OrganizerColorMask?> _prepare(
    Uint8List png,
    String category,
  ) async {
    try {
      final codec = await ui.instantiateImageCodec(
        png,
        targetWidth: 768,
        allowUpscaling: false,
      );
      try {
        final image = (await codec.getNextFrame()).image;
        try {
          final pixels = await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          if (pixels == null) return null;
          final mask = await compute(_selectMaterial, (
            pixels.buffer.asUint8List(),
            category,
          ));
          return mask == null
              ? null
              : OrganizerColorMask(image.width, image.height, mask);
        } finally {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  Future<ui.Image> decode() async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    try {
      final descriptor = ui.ImageDescriptor.raw(
        buffer,
        width: width,
        height: height,
        pixelFormat: ui.PixelFormat.rgba8888,
      );
      try {
        final codec = await descriptor.instantiateCodec();
        try {
          return (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }
}

Uint8List? _selectMaterial((Uint8List, String) input) {
  final (pixels, category) = input;
  final mask = Uint8List(pixels.length);
  var visible = 0;
  var selected = 0;
  var hasTransparentBackground = false;
  for (var i = 0; i < pixels.length; i += 4) {
    final alpha = pixels[i + 3];
    if (alpha < 32) hasTransparentBackground = true;
    if (alpha < 128) continue;
    visible++;
    final r = pixels[i];
    final g = pixels[i + 1];
    final b = pixels[i + 2];
    final purple = r > g + 22 && b > g + 12;
    final red = r > g + 27 && r > b + 24 && b >= g - 9;
    final blue = b > r + 24 && b > g + 15;
    final pale =
        r > 165 &&
        g > 155 &&
        b > 150 &&
        (r - b).abs() < 24 &&
        (g - r).abs() < 16 &&
        (g - b).abs() < 18;
    final inRegion = switch (category) {
      'Çiçek' => purple || red,
      'Balon' => purple || red || blue,
      'LED' => (purple || red || blue) && r + g + b > 410,
      'Fon Perde' => purple || red || blue || pale,
      'Taht' => purple || red || blue,
      _ => false,
    };
    if (!inRegion) continue;
    selected++;
    mask[i + 3] = alpha;
  }
  // SAM alfa sınırı bütün nesneyi gösterir. Malzeme ayrımı yapılamıyorsa
  // dekorun tamamını boyamak yerine özgün kesiti kullan.
  if (!hasTransparentBackground ||
      selected < 64 ||
      selected < visible * .05 ||
      selected > visible * .95) {
    return null;
  }
  return mask;
}
