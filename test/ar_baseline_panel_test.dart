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
}
