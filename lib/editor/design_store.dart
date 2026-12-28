import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../room_analysis/room_analysis_client.dart';
import 'catalog_product.dart';
import 'decor_item.dart';
import 'editor_controller.dart';

class SavedDesign {
  SavedDesign({
    required this.id,
    required this.name,
    required Map<DecorItem, DecorPlacement> placements,
    required List<DecorItem> layerOrder,
    this.event,
    this.previewPng,
    this.localBackground,
    this.localCurtainTint,
  }) : placements = Map.unmodifiable(placements),
       layerOrder = List.unmodifiable(layerOrder);

  final String id;
  final String name;
  final Map<DecorItem, DecorPlacement> placements;
  final List<DecorItem> layerOrder;
  final String? event;
  final Uint8List? previewPng;
  final RoomDesignBackground? localBackground;
  final int? localCurtainTint;

  Iterable<DecorItem> get _storedOrder => layerOrder.where(
    (item) => DecorItem.values.contains(item) || placements.containsKey(item),
  );

  Map<String, Object> toJson({bool includeLocalPhoto = false}) {
    // One image payload per product, with separate transforms per instance.
    final encodedSources = <String>{};
    return {
      'version': 1,
      'id': id,
      'name': name,
      'event': ?event,
      if (previewPng case final png?) 'previewPng': base64Encode(png),
      // Ham mekân fotoğrafı yalnız cihazdaki tasarım dosyasına yazılır.
      if (includeLocalPhoto && localBackground != null)
        'localRoom': _encodeRoom(localBackground!, localCurtainTint),
      'layerOrder': _storedOrder.map((item) => item.name).toList(),
      'items': [
        for (final (z, item) in _storedOrder.indexed)
          if (placements[item] case final placement?)
            {
              'decorId': item.catalogSource.name,
              'instanceId': ?item.instanceId,
              'x': placement.x,
              'y': placement.y,
              'scale': placement.scale,
              'z': z,
              if (encodedSources.add(item.catalogSource.name)) ...{
                if (item.product case final product?)
                  'product': product.toJson(),
                if (item.cutoutPng case final cutout?) ...{
                  'cutoutPng': base64Encode(cutout),
                  'cutoutCategory': item.assetCategory,
                  'cutoutAspectRatio': item.imageAspectRatio!,
                  'cutoutName': item.label,
                  if (includeLocalPhoto && item.photoBounds != null) ...{
                    'sourceAnalysisId': item.sourceAnalysisId,
                    'photoBounds': [
                      item.photoBounds!.left,
                      item.photoBounds!.top,
                      item.photoBounds!.right,
                      item.photoBounds!.bottom,
                    ],
                  },
                },
              },
              'tint': ?placement.tint,
              'opacity': placement.opacity,
              'quantity': placement.quantity,
            },
      ],
    };
  }

  factory SavedDesign.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1 ||
        json['id'] is! String ||
        !RegExp(r'^\d+$').hasMatch(json['id'] as String) ||
        json['name'] is! String ||
        (json['name'] as String).trim().isEmpty ||
        json['items'] is! List) {
      throw const FormatException(
        'Tasarım kaydı geçersiz veya sürümü desteklenmiyor.',
      );
    }
    final room = json['localRoom'];
    final roomId = room is Map<String, dynamic> ? room['analysisId'] : null;
    final cutouts = <RoomCutout>[];
    final placements = <DecorItem, DecorPlacement>{};
    final byLayer = <int, DecorItem>{};
    final sources = {
      for (final item in {
        ...DecorItem.values,
        ...DecorItem.sampleCurtains,
        ...DecorItem.weddingFlowers,
        ...DecorItem.kinaProducts,
        ...DecorItem.weddingProducts,
        ...DecorItem.engagementProducts,
        ...DecorItem.brideProducts,
        ...DecorItem.birthdayProducts,
        ...DecorItem.genderRevealProducts,
      })
        item.name: item,
    };
    for (final raw in json['items'] as List) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Tasarım parçası geçersiz.');
      }
      DecorItem item;
      if (sources[raw['decorId']] case final source?) {
        item = source;
      } else if (raw['cutoutPng'] case final String encoded) {
        final id = raw['decorId'];
        final aspect = raw['cutoutAspectRatio'];
        if (id is! String ||
            !RegExp(r'^photo-cutout-[a-f0-9]{12}-[a-f0-9]{16}$').hasMatch(id) ||
            aspect is! num ||
            !aspect.isFinite ||
            aspect <= 0 ||
            encoded.length > 4 * 1024 * 1024) {
          throw const FormatException('Kesit kaydı geçersiz.');
        }
        final png = base64Decode(encoded);
        if (png.length < 8 ||
            png[0] != 137 ||
            png[1] != 80 ||
            png[2] != 78 ||
            png[3] != 71) {
          throw const FormatException('Kesit PNG biçiminde olmalı.');
        }
        final rawName = raw['cutoutName'];
        final label =
            rawName is String &&
                rawName.trim().isNotEmpty &&
                rawName.length <= 60
            ? rawName.trim()
            : 'Seçili kesit';
        Rect? photoBounds;
        if (raw['photoBounds'] case final List bounds?) {
          if (raw['sourceAnalysisId'] != roomId ||
              roomId is! String ||
              bounds.length != 4 ||
              !bounds.every(
                (v) => v is num && v.isFinite && v >= 0 && v <= 1,
              )) {
            throw const FormatException('Kesit fotoğrafla eşleşmiyor.');
          }
          photoBounds = Rect.fromLTRB(
            (bounds[0] as num).toDouble(),
            (bounds[1] as num).toDouble(),
            (bounds[2] as num).toDouble(),
            (bounds[3] as num).toDouble(),
          );
          if (photoBounds.isEmpty) {
            throw const FormatException('Kesit alanı geçersiz.');
          }
          cutouts.add(
            RoomCutout(
              id.substring('photo-cutout-'.length),
              photoBounds,
              png,
              name: label,
              category: raw['cutoutCategory'] as String? ?? 'Diğer',
            ),
          );
        }
        item = DecorItem.photoCutout(
          id.substring('photo-cutout-'.length),
          png,
          aspect.toDouble(),
          label: label,
          category: raw['cutoutCategory'] as String? ?? 'Diğer',
          photoBounds: photoBounds,
          sourceAnalysisId: photoBounds == null ? null : roomId as String,
        );
      } else if (raw['product'] is Map<String, dynamic>) {
        item = DecorItem.catalog(
          CatalogProduct.fromJson(raw['product'] as Map<String, dynamic>),
        );
        if (item.name != raw['decorId']) {
          throw const FormatException('Ürün kimliği eşleşmiyor.');
        }
      } else {
        throw const FormatException('Kayıtta tanınmayan dekor var.');
      }
      sources[item.name] = item;
      final instanceId = raw['instanceId'];
      if (instanceId != null) {
        if (instanceId is! String ||
            !RegExp(r'^\d{1,15}$').hasMatch(instanceId)) {
          throw const FormatException('Dekor örneği kimliği geçersiz.');
        }
        item = item.asInstance(instanceId);
      }
      double number(String key, double min, double max) {
        final value = raw[key];
        if (value is! num || !value.isFinite || value < min || value > max) {
          throw FormatException('Geçersiz dekor değeri: $key');
        }
        return value.toDouble();
      }

      final z = raw['z'];
      if (placements.containsKey(item) ||
          z is! int ||
          z < 0 ||
          byLayer.containsKey(z)) {
        throw const FormatException('Kayıtta yinelenen dekor veya katman var.');
      }
      final tint = raw['tint'];
      final quantity = raw['quantity'] ?? 1;
      if (tint != null && (tint is! int || tint < 0 || tint > 0xffffffff) ||
          quantity is! int ||
          quantity < 1 ||
          quantity > 999) {
        throw const FormatException('Ürün rengi veya adedi geçersiz.');
      }
      placements[item] = DecorPlacement(
        x: number('x', 0, 1),
        y: number('y', 0, 1),
        scale: number('scale', 0.6, 1.4),
        tint: tint as int?,
        opacity: raw.containsKey('opacity') ? number('opacity', 0, 1) : 1,
        quantity: quantity,
      );
      byLayer[z] = item;
    }
    final orderNames = json['layerOrder'];
    final known = {
      for (final item in [...DecorItem.values, ...placements.keys])
        item.name: item,
    };
    final legacySamples = DecorItem.sampleCurtains
        .map((item) => item.name)
        .toSet();
    if (orderNames is! List ||
        !known.keys.every(orderNames.contains) ||
        orderNames.toSet().length != orderNames.length ||
        orderNames.any(
          (name) => !known.containsKey(name) && !legacySamples.contains(name),
        )) {
      throw const FormatException('Katman sırası geçersiz.');
    }
    final order = orderNames
        .where(known.containsKey)
        .map((name) => known[name]!)
        .toList();
    for (final entry in byLayer.entries) {
      if (entry.key >= orderNames.length ||
          orderNames[entry.key] != entry.value.name) {
        throw const FormatException('Ürün katmanı kayıt sırasıyla eşleşmiyor.');
      }
    }
    final rawPreview = json['previewPng'];
    final Uint8List? preview;
    if (rawPreview == null) {
      preview = null;
    } else if (rawPreview is String && rawPreview.length <= 5 * 1024 * 1024) {
      preview = base64Decode(rawPreview);
      if (preview.length < 8 ||
          preview[0] != 137 ||
          preview[1] != 80 ||
          preview[2] != 78 ||
          preview[3] != 71) {
        throw const FormatException('Tasarım görseli geçersiz.');
      }
    } else {
      throw const FormatException('Tasarım görseli geçersiz.');
    }
    RoomDesignBackground? background;
    if (room is Map<String, dynamic>) {
      final data = room['photo'];
      final width = room['width'];
      final height = room['height'];
      if (roomId is! String ||
          !RegExp(r'^[a-f0-9]{32}$').hasMatch(roomId) ||
          data is! String ||
          data.length > 32 * 1024 * 1024 ||
          width is! num ||
          height is! num ||
          !width.isFinite ||
          !height.isFinite ||
          width <= 0 ||
          height <= 0 ||
          width * height > 40000000) {
        throw const FormatException('Kaydedilen oda fotoğrafı geçersiz.');
      }
      final photo = _roomImage(data);
      final analysis = RoomAnalysis(
        analysisId: roomId,
        size: Size(width.toDouble(), height.toDouble()),
        photo: photo,
        wallMask: room['wallMask'] == null
            ? null
            : _roomImage(room['wallMask']),
        floorMask: room['floorMask'] == null
            ? null
            : _roomImage(room['floorMask']),
        detections: List.unmodifiable(
          (room['detections'] as List? ?? const []).map(_decodeDetection),
        ),
        curtain: _decodeSavedCurtain(
          room['curtain'],
          Size(width.toDouble(), height.toDouble()),
        ),
        curtainStatus: room['curtainStatus'] as String?,
        cutouts: List.unmodifiable(
          (room['cutouts'] as List?)?.map(_decodeCutout) ?? cutouts,
        ),
        approvedCutoutIds: (room['approvedCutoutIds'] as List?)
            ?.cast<String>()
            .toSet(),
      );
      background = RoomDesignBackground(
        analysis,
        room['displayPhoto'] == null ? photo : _roomImage(room['displayPhoto']),
        generated: room['generated'] as bool? ?? false,
        widthCm: (room['widthCm'] as num?)?.toDouble(),
        heightCm: (room['heightCm'] as num?)?.toDouble(),
      );
    }
    final restored = expandLegacyQuantities(placements, order);
    return SavedDesign(
      id: json['id'] as String,
      name: json['name'] as String,
      placements: restored.placements,
      layerOrder: restored.order,
      event: json['event'] is String ? json['event'] as String : null,
      previewPng: preview,
      localBackground: background,
      localCurtainTint: room is Map<String, dynamic>
          ? room['curtainTint'] as int?
          : null,
    );
  }
}

List<double> _encodeBounds(Rect bounds) => [
  bounds.left,
  bounds.top,
  bounds.right,
  bounds.bottom,
];

List<Object> _encodeDetection(RoomDetection detection) => [
  detection.label,
  _encodeBounds(detection.bounds),
];

Map<String, Object?> _encodeRoom(RoomDesignBackground room, int? tint) {
  final analysis = room.analysis;
  final curtain = analysis.curtain;
  return {
    'analysisId': analysis.analysisId,
    'photo': base64Encode(analysis.photo),
    if (!identical(room.photo, analysis.photo))
      'displayPhoto': base64Encode(room.photo),
    'generated': room.generated,
    'width': analysis.size.width,
    'height': analysis.size.height,
    'widthCm': ?room.widthCm,
    'heightCm': ?room.heightCm,
    'curtainTint': ?tint,
    'curtainStatus': ?analysis.curtainStatus,
    if (analysis.wallMask case final mask?) 'wallMask': base64Encode(mask),
    if (analysis.floorMask case final mask?) 'floorMask': base64Encode(mask),
    'detections': analysis.detections.map(_encodeDetection).toList(),
    'cutouts': [
      for (final part in analysis.cutouts)
        {
          'id': part.id,
          'bounds': _encodeBounds(part.bounds),
          'png': base64Encode(part.png),
          'name': part.name,
          'category': part.category,
          'removalMask': ?part.removalMask,
        },
    ],
    if (analysis.approvedCutoutIds case final approved?)
      'approvedCutoutIds': approved.toList(),
    if (curtain != null)
      'curtain': {
        'bounds': _encodeBounds(curtain.bounds),
        'detection': _encodeDetection(curtain.detection),
        'png': base64Encode(curtain.cutout),
        'alpha': curtain.encodedAlpha,
        'shadow': curtain.shadow,
        'midtone': curtain.midtone,
        'highlight': curtain.highlight,
        'sourceBurgundy': curtain.sourceBurgundy,
      },
  };
}

Uint8List _roomImage(Object? value) {
  final bytes = base64Decode(value as String);
  final png =
      bytes.length >= 8 &&
      bytes[0] == 137 &&
      bytes[1] == 80 &&
      bytes[2] == 78 &&
      bytes[3] == 71;
  final jpeg =
      bytes.length >= 3 &&
      bytes[0] == 255 &&
      bytes[1] == 216 &&
      bytes[2] == 255;
  if (!png && !jpeg) {
    throw const FormatException('Kayıtlı oda görseli geçersiz.');
  }
  return bytes;
}

Rect _decodeBounds(Object? value) {
  if (value is! List ||
      value.length != 4 ||
      !value.every((v) => v is num && v.isFinite)) {
    throw const FormatException('Kayıtlı oda koordinatları geçersiz.');
  }
  final n = value.cast<num>().map((v) => v.toDouble()).toList();
  final rect = Rect.fromLTRB(n[0], n[1], n[2], n[3]);
  if (rect.isEmpty) throw const FormatException('Kayıtlı oda alanı boş.');
  return rect;
}

RoomDetection _decodeDetection(dynamic entry) =>
    RoomDetection(entry[0] as String, _decodeBounds(entry[1]));

RoomCutout _decodeCutout(dynamic entry) => RoomCutout(
  entry['id'] as String,
  _decodeBounds(entry['bounds']),
  _roomImage(entry['png']),
  name: entry['name'] as String,
  category: entry['category'] as String,
  removalMask: entry['removalMask'] as String?,
);

RoomCurtain? _decodeSavedCurtain(Object? value, Size size) {
  if (value == null) return null;
  final entry = value as Map<String, dynamic>;
  final rect = _decodeBounds(entry['bounds']);
  final alpha = base64Decode(entry['alpha'] as String);
  if (rect.left < 0 ||
      rect.top < 0 ||
      rect.right > size.width ||
      rect.bottom > size.height ||
      rect.width != rect.width.round() ||
      rect.height != rect.height.round() ||
      alpha.length != rect.width.toInt() * rect.height.toInt()) {
    throw const FormatException('Kayıtlı perde maskesi geçersiz.');
  }
  return RoomCurtain(
    rect,
    _decodeDetection(entry['detection']),
    _roomImage(entry['png']),
    alpha,
    shadow: entry['shadow'] as int,
    midtone: entry['midtone'] as int,
    highlight: entry['highlight'] as int,
    sourceBurgundy: entry['sourceBurgundy'] as bool,
  );
}

class DesignStore {
  DesignStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _appDirectory;

  final Future<Directory> Function() _directory;

  static Future<Directory> _appDirectory() async {
    final path = await const MethodChannel('dekora/design_storage')
        .invokeMethod<String>('directory');
    if (path == null) {
      throw const FileSystemException('Kalıcı kayıt dizini bulunamadı.');
    }
    return Directory(path);
  }

  Future<List<SavedDesign>> list() async {
    final directory = await _directory();
    if (!await directory.exists()) return [];
    final result = <SavedDesign>[];
    await for (final file in directory.list()) {
      if (file is File && file.path.endsWith('.json')) {
        final design = SavedDesign.fromJson(
          jsonDecode(await file.readAsString()) as Map<String, dynamic>,
        );
        if (file.uri.pathSegments.last != '${design.id}.json') {
          throw const FormatException(
            'Tasarım kimliği dosya adıyla eşleşmiyor.',
          );
        }
        result.add(design);
      }
    }
    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return result;
  }

  Future<void> delete(String id) async {
    if (!RegExp(r'^\d+$').hasMatch(id)) {
      throw const FormatException('Tasarım kimliği geçersiz.');
    }
    final directory = await _directory();
    final file = File('${directory.path}/$id.json');
    if (await file.exists()) await file.delete();
  }

  Future<void> save(SavedDesign design) async {
    // Validate before touching an existing saved design.
    final json = design.toJson(includeLocalPhoto: true);
    SavedDesign.fromJson(json);
    final directory = await _directory();
    await directory.create(recursive: true);
    final target = File('${directory.path}/${design.id}.json');
    final pending = File('${target.path}.tmp');
    try {
      await pending.writeAsString(jsonEncode(json), flush: true);
      // Same-directory rename is atomic on the target Android filesystem.
      await pending.rename(target.path);
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  }
}
