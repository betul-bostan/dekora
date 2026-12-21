import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'room_analysis_client.dart';

Future<Uint8List> buildWallFloorBackground(RoomAnalysis analysis) async {
  final wallMask = analysis.wallMask;
  final floorMask = analysis.floorMask;
  if (wallMask == null ||
      wallMask.isEmpty ||
      floorMask == null ||
      floorMask.isEmpty) {
    throw const RoomAnalysisException('Duvar veya zemin maskesi eksik.');
  }

  // A50 önizlemesi için üç görseli aynı oranda küçült. Önce hepsinin
  // EXIF sonrası özgün analiz boyutuna uyduğunu doğrula.
  final scale = math.min(1.0, 1080 / analysis.size.longestSide);
  final width = math.max(1, (analysis.size.width * scale).round());
  final height = math.max(1, (analysis.size.height * scale).round());
  final pixels = await _rgba(analysis.photo, analysis.size, width, height);

  // Yalnız SegFormer duvar/zemin birleşimi fotoğraf rengini korur.
  // Diğer pikseller nötr renkle doldurulur. YOLO kutuları kullanılmaz.
  final wall = await _rgba(wallMask, analysis.size, width, height);
  final floor = await _rgba(floorMask, analysis.size, width, height);
  for (var i = 0; i < pixels.length; i += 4) {
    if (wall[i] >= 128 || floor[i] >= 128) continue;
    pixels[i] = 0xe5;
    pixels[i + 1] = 0xe1;
    pixels[i + 2] = 0xdb;
    pixels[i + 3] = 0xff;
  }

  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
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
        final image = (await codec.getNextFrame()).image;
        try {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          if (png == null) throw StateError('Arka plan oluşturulamadı.');
          return Uint8List.sublistView(png);
        } finally {
          image.dispose();
        }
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

Future<Uint8List> _rgba(
  Uint8List bytes,
  ui.Size sourceSize,
  int width,
  int height,
) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      if (descriptor.width != sourceSize.width ||
          descriptor.height != sourceSize.height) {
        throw const RoomAnalysisException(
          'Fotoğraf ve maske boyutları analizle eşleşmiyor.',
        );
      }
      final codec = await descriptor.instantiateCodec(
        targetWidth: width,
        targetHeight: height,
      );
      try {
        final image = (await codec.getNextFrame()).image;
        try {
          final rgba = await image.toByteData();
          if (rgba == null) throw StateError('Görsel okunamadı.');
          return Uint8List.sublistView(rgba);
        } finally {
          image.dispose();
        }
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
