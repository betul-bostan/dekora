import 'dart:convert';
import 'dart:typed_data';

import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

// Physical visibility reference: 4aae073. Keep orientation experiments separate.
ARNode createBaselinePanelNode(String path) => ARNode(
  type: NodeType.fileSystemAppFolderGLTF2,
  uri: path,
  position: vector.Vector3.zero(),
  scale: vector.Vector3.all(1),
);

String buildBaselinePanelGltf(double aspectRatio) {
  const width = 1.2;
  final safeAspect = aspectRatio.clamp(0.5, 2.5);
  final height = width / safeAspect;
  final binary = ByteData(92);
  final positions = <double>[
    -width / 2,
    0,
    0,
    width / 2,
    0,
    0,
    width / 2,
    height,
    0,
    -width / 2,
    height,
    0,
  ];
  for (var index = 0; index < positions.length; index++) {
    binary.setFloat32(index * 4, positions[index], Endian.little);
  }
  const textureCoordinates = <double>[0, 1, 1, 1, 1, 0, 0, 0];
  for (var index = 0; index < textureCoordinates.length; index++) {
    binary.setFloat32(48 + index * 4, textureCoordinates[index], Endian.little);
  }
  const indices = <int>[0, 1, 2, 0, 2, 3];
  for (var index = 0; index < indices.length; index++) {
    binary.setUint16(80 + index * 2, indices[index], Endian.little);
  }
  final encodedBuffer = base64Encode(binary.buffer.asUint8List());

  return jsonEncode({
    'asset': {'version': '2.0', 'generator': 'DEKORA Evimde Gör v1'},
    'extensionsUsed': ['KHR_materials_unlit'],
    'scene': 0,
    'scenes': [
      {
        'nodes': [0],
      },
    ],
    'nodes': [
      {'mesh': 0},
    ],
    'meshes': [
      {
        'primitives': [
          {
            'attributes': {'POSITION': 0, 'TEXCOORD_0': 1},
            'indices': 2,
            'material': 0,
          },
        ],
      },
    ],
    'materials': [
      {
        'doubleSided': true,
        'alphaMode': 'BLEND',
        'extensions': {'KHR_materials_unlit': {}},
        'pbrMetallicRoughness': {
          'baseColorTexture': {'index': 0},
          'metallicFactor': 0,
          'roughnessFactor': 1,
        },
      },
    ],
    'textures': [
      {'sampler': 0, 'source': 0},
    ],
    'samplers': [
      {'magFilter': 9729, 'minFilter': 9729, 'wrapS': 33071, 'wrapT': 33071},
    ],
    'images': [
      {'uri': 'composition.png'},
    ],
    'buffers': [
      {
        'byteLength': 92,
        'uri': 'data:application/octet-stream;base64,$encodedBuffer',
      },
    ],
    'bufferViews': [
      {'buffer': 0, 'byteOffset': 0, 'byteLength': 48, 'target': 34962},
      {'buffer': 0, 'byteOffset': 48, 'byteLength': 32, 'target': 34962},
      {'buffer': 0, 'byteOffset': 80, 'byteLength': 12, 'target': 34963},
    ],
    'accessors': [
      {
        'bufferView': 0,
        'componentType': 5126,
        'count': 4,
        'type': 'VEC3',
        'min': [-width / 2, 0, 0],
        'max': [width / 2, height, 0],
      },
      {'bufferView': 1, 'componentType': 5126, 'count': 4, 'type': 'VEC2'},
      {'bufferView': 2, 'componentType': 5123, 'count': 6, 'type': 'SCALAR'},
    ],
  });
}
