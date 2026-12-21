import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:dekora/room_analysis/wall_floor_background.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint8List> _png(List<int> pixels, int width) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(
    Uint8List.fromList(pixels),
  );
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: 1,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
  image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  return Uint8List.sublistView(bytes);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'SegFormer bölgelerinin rengini korur ve diğer pikselleri nötrleştirir',
    () async {
      final photo = await _png([
        21,
        22,
        23,
        255,
        41,
        42,
        43,
        255,
        61,
        62,
        63,
        255,
      ], 3);
      const black = [0, 0, 0, 255];
      const white = [255, 255, 255, 255];
      final analysis = RoomAnalysis(
        analysisId: 'room',
        size: const ui.Size(3, 1),
        photo: photo,
        wallMask: await _png([...white, ...black, ...black], 3),
        floorMask: await _png([...black, ...white, ...black], 3),
        detections: const [
          RoomDetection('Koltuk', ui.Rect.fromLTWH(0, 0, 3, 1)),
        ],
      );
      final output = await buildWallFloorBackground(analysis);
      final codec = await ui.instantiateImageCodec(output);
      final image = (await codec.getNextFrame()).image;
      addTearDown(codec.dispose);
      addTearDown(image.dispose);
      expect(Uint8List.sublistView((await image.toByteData())!), [
        21,
        22,
        23,
        255,
        41,
        42,
        43,
        255,
        0xe5,
        0xe1,
        0xdb,
        255,
      ]);
    },
  );
}
