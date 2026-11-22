import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'decor_item.dart';
import 'editor_controller.dart';

class SavedDesign {
  SavedDesign({
    required this.id,
    required this.name,
    required Map<DecorItem, DecorPlacement> placements,
    required List<DecorItem> layerOrder,
  }) : placements = Map.unmodifiable(placements),
       layerOrder = List.unmodifiable(layerOrder);

  final String id;
  final String name;
  final Map<DecorItem, DecorPlacement> placements;
  final List<DecorItem> layerOrder;

  Map<String, Object> toJson() => {
    'version': 1,
    'id': id,
    'name': name,
    'layerOrder': layerOrder.map((item) => item.name).toList(),
    'items': [
      for (final item in layerOrder)
        if (placements[item] case final placement?)
          {
            'decorId': item.name,
            'x': placement.x,
            'y': placement.y,
            'scale': placement.scale,
            'z': layerOrder.indexOf(item),
          },
    ],
  };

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
    final placements = <DecorItem, DecorPlacement>{};
    final byLayer = <int, DecorItem>{};
    for (final raw in json['items'] as List) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Tasarım parçası geçersiz.');
      }
      final matches = DecorItem.values.where((e) => e.name == raw['decorId']);
      if (matches.isEmpty) {
        throw const FormatException('Kayıtta tanınmayan dekor var.');
      }
      final item = matches.single;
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
      placements[item] = DecorPlacement(
        x: number('x', 0, 1),
        y: number('y', 0, 1),
        scale: number('scale', 0.6, 1.4),
      );
      byLayer[z] = item;
    }
    final orderNames = json['layerOrder'];
    if (orderNames is! List ||
        orderNames.length != DecorItem.values.length ||
        orderNames.toSet().length != orderNames.length ||
        orderNames.any(
          (name) => !DecorItem.values.any((item) => item.name == name),
        )) {
      throw const FormatException('Katman sırası geçersiz.');
    }
    final order = orderNames
        .map(
          (name) => DecorItem.values.singleWhere((item) => item.name == name),
        )
        .toList();
    for (final entry in byLayer.entries) {
      if (entry.key >= order.length || order[entry.key] != entry.value) {
        throw const FormatException('Ürün katmanı kayıt sırasıyla eşleşmiyor.');
      }
    }
    return SavedDesign(
      id: json['id'] as String,
      name: json['name'] as String,
      placements: placements,
      layerOrder: order,
    );
  }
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

  Future<void> save(SavedDesign design) async {
    // Validate before touching an existing saved design.
    SavedDesign.fromJson(design.toJson());
    final directory = await _directory();
    await directory.create(recursive: true);
    final target = File('${directory.path}/${design.id}.json');
    final pending = File('${target.path}.tmp');
    try {
      await pending.writeAsString(jsonEncode(design.toJson()), flush: true);
      // Same-directory rename is atomic on the target Android filesystem.
      await pending.rename(target.path);
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  }
}
