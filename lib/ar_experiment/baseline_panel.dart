import 'dart:convert';
import 'dart:typed_data';

import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

// Physical visibility reference: 4aae073. Keep orientation experiments separate.
ARNode createBaselinePanelNode(String path, {vector.Vector4? rotation}) =>
    ARNode(
      type: NodeType.fileSystemAppFolderGLTF2,
      uri: path,
      position: vector.Vector3.zero(),
      scale: vector.Vector3.all(1),
      rotation: rotation,
    );

String buildBaselinePanelGltf(double aspectRatio, {bool readableBack = false}) {
  const width = 1.2;
  final safeAspect = aspectRatio.clamp(0.5, 2.5);
  final height = width / safeAspect;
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
  final vertices = [...positions, if (readableBack) ...positions];
  // DÜZLEM UV: Arka yüzün bakış yönünde sağ ve sol tersine döner.
  // Ayrı ters winding ve U koordinatı yazıyı iki tarafta da okunur tutar.
  final uv = <double>[
    0,
    1,
    1,
    1,
    1,
    0,
    0,
    0,
    if (readableBack) ...[1, 1, 0, 1, 0, 0, 1, 0],
  ];
  final indices = [
    0,
    1,
    2,
    0,
    2,
    3,
    if (readableBack) ...[4, 6, 5, 4, 7, 6],
  ];
  final uvOffset = vertices.length * 4;
  final indexOffset = uvOffset + uv.length * 4;
  final byteLength = indexOffset + indices.length * 2;
  final binary = ByteData(byteLength);
  for (var index = 0; index < vertices.length; index++) {
    binary.setFloat32(index * 4, vertices[index], Endian.little);
  }
  for (var index = 0; index < uv.length; index++) {
    binary.setFloat32(uvOffset + index * 4, uv[index], Endian.little);
  }
  for (var index = 0; index < indices.length; index++) {
    binary.setUint16(indexOffset + index * 2, indices[index], Endian.little);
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
        'doubleSided': !readableBack,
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
        'byteLength': byteLength,
        'uri': 'data:application/octet-stream;base64,$encodedBuffer',
      },
    ],
    'bufferViews': [
      {'buffer': 0, 'byteOffset': 0, 'byteLength': uvOffset, 'target': 34962},
      {
        'buffer': 0,
        'byteOffset': uvOffset,
        'byteLength': uv.length * 4,
        'target': 34962,
      },
      {
        'buffer': 0,
        'byteOffset': indexOffset,
        'byteLength': indices.length * 2,
        'target': 34963,
      },
    ],
    'accessors': [
      {
        'bufferView': 0,
        'componentType': 5126,
        'count': vertices.length ~/ 3,
        'type': 'VEC3',
        'min': [-width / 2, 0, 0],
        'max': [width / 2, height, 0],
      },
      {
        'bufferView': 1,
        'componentType': 5126,
        'count': uv.length ~/ 2,
        'type': 'VEC2',
      },
      {
        'bufferView': 2,
        'componentType': 5123,
        'count': indices.length,
        'type': 'SCALAR',
      },
    ],
  });
}
