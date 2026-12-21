import 'dart:convert';
import 'dart:typed_data';

import 'package:dekora/ar_experiment/baseline_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  test('referans pano iki taraftan çizilir ve PNG yönünü korur', () {
    final gltf = jsonDecode(buildBaselinePanelGltf(1.5));
    expect(gltf['materials'][0]['doubleSided'], isTrue);
    expect(gltf['materials'][0]['alphaMode'], 'BLEND');
    expect(gltf['images'][0]['uri'], 'composition.png');
    final uri = gltf['buffers'][0]['uri'] as String;
    final data = ByteData.sublistView(base64Decode(uri.split(',').last));
    expect(
      List.generate(8, (i) => data.getFloat32(48 + i * 4, Endian.little)),
      [0, 1, 1, 1, 1, 0, 0, 0],
    );
    expect(data.getFloat32(0, Endian.little), closeTo(-0.6, 0.0001));
    expect(data.getFloat32(28, Endian.little), closeTo(0.8, 0.0001));
  });

  test(
    'node referans sürümdeki gibi ek dönüş olmadan anchor altında kalır',
    () {
      final node = createBaselinePanelNode('/cache/composition_panel.gltf');
      expect(node.transform.storage, Matrix4.identity().storage);
      expect(node.uri, '/cache/composition_panel.gltf');
    },
  );

  test('08 panosunun iki yüzü de kendi bakış yönünde okunur', () {
    final gltf = jsonDecode(buildBaselinePanelGltf(1.5, readableBack: true));
    final uri = gltf['buffers'][0]['uri'] as String;
    final data = ByteData.sublistView(base64Decode(uri.split(',').last));
    final uvOffset = gltf['bufferViews'][1]['byteOffset'] as int;
    final indexOffset = gltf['bufferViews'][2]['byteOffset'] as int;
    expect(gltf['materials'][0]['doubleSided'], isFalse);
    expect(gltf['accessors'][0]['count'], 8);
    expect(
      List.generate(
        16,
        (i) => data.getFloat32(uvOffset + i * 4, Endian.little),
      ),
      [0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1, 0, 0, 1, 0],
    );
    expect(
      List.generate(
        12,
        (i) => data.getUint16(indexOffset + i * 2, Endian.little),
      ),
      [0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6],
    );
  });
}
