import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../room_analysis/room_analysis_client.dart';

/// 05 ve 06 aynı özgün kesitten üretilen renkli piksel verisini paylaşır.
class PhotoCurtainRecolor extends ImageProvider<PhotoCurtainRecolor> {
  const PhotoCurtainRecolor(this.curtain, this.color);

  final RoomCurtain curtain;
  final Color color;

  @override
  Future<PhotoCurtainRecolor> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    PhotoCurtainRecolor key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(key._load());

  Future<ImageInfo> _load() async {
    final original = await ui.instantiateImageCodec(curtain.cutout);
    final ui.Image source;
    try {
      source = (await original.getNextFrame()).image;
    } finally {
      original.dispose();
    }

    final width = source.width;
    final height = source.height;
    final ByteData? data;
    try {
      data = await source.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
    } finally {
      source.dispose();
    }
    if (data == null) throw StateError('Özgün kumaş kesiti okunamadı.');
    final pixels = await compute(_replaceFabricColor, (
      pixels: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      width: width,
      shadow: curtain.shadow,
      midtone: curtain.midtone,
      highlight: curtain.highlight,
      color: color.toARGB32(),
    ));
    final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final codec = await descriptor.instantiateCodec();
      try {
        final frame = await codec.getNextFrame();
        return ImageInfo(image: frame.image);
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
      buffer.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PhotoCurtainRecolor &&
      identical(curtain, other.curtain) &&
      color == other.color;

  @override
  int get hashCode => Object.hash(curtain, color);
}

typedef _FabricPixels = ({
  Uint8List pixels,
  int width,
  int shadow,
  int midtone,
  int highlight,
  int color,
});

Uint8List _replaceFabricColor(_FabricPixels input) {
  final source = input.pixels;
  final result = Uint8List(source.length);
  final stride = input.width * 4;
  final shadow = input.shadow.clamp(1, 252);
  final midtone = input.midtone.clamp(shadow + 1, 253);
  final highlight = input.highlight.clamp(midtone + 1, 254);
  final tone = Color(input.color);
  final shades = List<Color>.generate(256, (luma) {
    // YÖNTEM: Kaynak kroması atılır. Kıvrımların gölge, orta ton ve
    // aydınlık sırası hedef kumaşın ışık aralığına yeniden eşlenir.
    final (from, to, dark, light) = switch (luma) {
      _ when luma <= shadow => (0, shadow, .48, .62),
      _ when luma <= midtone => (shadow, midtone, .62, .89),
      _ when luma <= highlight => (midtone, highlight, .89, 1.03),
      _ => (highlight, 255, 1.03, 1.055),
    };
    final level = dark + (light - dark) * (luma - from) / (to - from);
    return Color.from(
      alpha: 1,
      red: (tone.r * level).clamp(0.0, 1.0),
      green: (tone.g * level).clamp(0.0, 1.0),
      blue: (tone.b * level).clamp(0.0, 1.0),
    );
  });

  for (var index = 3; index < source.length; index += 4) {
    final mask = source[index];
    if (mask == 0) continue;
    final column = index % stride;
    final edge =
        column == 3 ||
        column == stride - 1 ||
        index < stride ||
        index + stride >= source.length ||
        source[index - 4] == 0 ||
        source[index + 4] == 0 ||
        source[index - stride] == 0 ||
        source[index + stride] == 0;
    // Yalnız maskenin iç sınırındaki bir piksel yumuşar. İç kısımda
    // kaynak bordo alttan görünmez. rgba8888 önceden çarpılmış alfa ister.
    final alpha = edge ? (mask * .86).round() : 255;
    final luma =
        (.2126 * source[index - 3] +
                .7152 * source[index - 2] +
                .0722 * source[index - 1])
            .round();
    final shade = shades[luma];
    result[index - 3] = (shade.r * alpha).round();
    result[index - 2] = (shade.g * alpha).round();
    result[index - 1] = (shade.b * alpha).round();
    result[index] = alpha;
  }
  return result;
}
