import 'dart:typed_data';
import 'dart:ui' as ui;

/// SAM'ın RGBA kesitinde alfa hem renk maskesi hem dokunma sınırıdır.
class CutoutAlpha {
  CutoutAlpha._(this.width, this.height, this._values);

  final int width;
  final int height;
  final Uint8List _values;

  static final _cache = Expando<Future<CutoutAlpha?>>('SAM alfa maskesi');

  static Future<CutoutAlpha?> load(Uint8List png) =>
      _cache[png] ??= _decode(png);

  static Future<CutoutAlpha?> _decode(Uint8List png) async {
    if (png.length < 33 ||
        png[0] != 137 ||
        png[1] != 80 ||
        png[2] != 78 ||
        png[3] != 71 ||
        (png[25] != 6 && png[25] != 4)) {
      return null;
    }
    try {
      final codec = await ui.instantiateImageCodec(png);
      try {
        final frame = (await codec.getNextFrame()).image;
        try {
          final rgba = await frame.toByteData();
          if (rgba == null) return null;
          final mask = Uint8List(frame.width * frame.height);
          var visible = false;
          for (var i = 0; i < mask.length; i++) {
            final alpha = rgba.getUint8(i * 4 + 3);
            mask[i] = alpha;
            visible |= alpha >= 160;
          }
          return visible
              ? CutoutAlpha._(frame.width, frame.height, mask)
              : null;
        } finally {
          frame.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  bool contains(double x, double y) =>
      x >= 0 &&
      y >= 0 &&
      x < 1 &&
      y < 1 &&
      _values[(y * height).floor() * width + (x * width).floor()] >= 64;
}
