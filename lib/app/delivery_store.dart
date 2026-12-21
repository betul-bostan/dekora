import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../editor/catalog_product.dart';
import '../editor/design_store.dart';

class ImportedRequest {
  const ImportedRequest(this.design, {this.status, this.colorApprovalStatus});

  factory ImportedRequest.fromJson(Map<String, dynamic> json) {
    String? optionalLabel(String key) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    return ImportedRequest(
      SavedDesign.fromJson(json),
      status: optionalLabel('status'),
      colorApprovalStatus: optionalLabel('colorApprovalStatus'),
    );
  }

  final SavedDesign design;
  final String? status;
  final String? colorApprovalStatus;

  Map<String, Object> toJson() => {
    ...design.toJson(),
    'status': ?status,
    'colorApprovalStatus': ?colorApprovalStatus,
  };
}

class DeliveryStore {
  DeliveryStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _appDirectory;

  final Future<Directory> Function() _directory;
  Future<void> _pending = Future.value();
  static const transfers = MethodChannel('dekora/transfers');

  static Future<Directory> _appDirectory() async {
    final root = await const MethodChannel('dekora/design_storage')
        .invokeMethod<String>('directory');
    if (root == null) {
      throw const FileSystemException('Uygulama kayıt alanı bulunamadı.');
    }
    return Directory('$root/delivery');
  }

  Future<List<CatalogProduct>> products() async => [
    for (final row in await _read('catalog')) CatalogProduct.fromJson(row),
  ];

  Future<List<SavedDesign>> requests() async => [
    for (final request in await importedRequests()) request.design,
  ];

  Future<List<ImportedRequest>> importedRequests() async => [
    for (final row in await _read('requests')) ImportedRequest.fromJson(row),
  ];

  Future<T> _mutate<T>(Future<T> Function() action) {
    final operation = _pending.then((_) => action());
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<List<CatalogProduct>> saveProducts(Iterable<CatalogProduct> items) =>
      _mutate(() async {
        final merged = {for (final item in await products()) item.id: item};
        for (final item in items) {
          merged[item.id] = CatalogProduct.fromJson(item.toJson());
        }
        final saved = List<CatalogProduct>.unmodifiable(merged.values);
        await _write(
          'catalog',
          saved.map((product) => product.toJson()).toList(),
        );
        return saved;
      });

  Future<void> saveRequest(SavedDesign design) async =>
      _saveImportedRequest(ImportedRequest.fromJson(design.toJson()));

  Future<void> _saveImportedRequest(ImportedRequest request) =>
      _mutate(() async {
        final merged = {
          for (final item in await importedRequests()) item.design.id: item,
        };
        merged[request.design.id] = request;
        await _write('requests', merged.values.map((p) => p.toJson()).toList());
      });

  Future<Map<String, dynamic>> profile() async {
    final rows = await _read('profile');
    return rows.isEmpty ? <String, dynamic>{} : rows.single;
  }

  Future<void> saveProfile(Map<String, dynamic> data) =>
      _mutate(() => _write('profile', [data]));

  Future<void> share(String kind, List<Map<String, Object?>> data) async {
    final payload = jsonEncode({'version': 1, 'kind': kind, 'data': data});
    await transfers.invokeMethod<void>('share', {
      'payload': payload,
      'kind': kind,
    });
  }

  Future<int?> import(String kind) async {
    final raw = await transfers.invokeMethod<String>('pick');
    if (raw == null) return null;
    final package = jsonDecode(raw);
    if (package is! Map ||
        package['version'] != 1 ||
        package['kind'] != kind ||
        package['data'] is! List) {
      throw const FormatException('Paket türü veya sürümü geçersiz.');
    }
    final rows = (package['data'] as List).cast<Map<String, dynamic>>();
    if (rows.isEmpty || rows.length > 100) {
      throw const FormatException('Paket içeriği geçersiz.');
    }
    if (kind == 'catalog') {
      final items = rows.map(CatalogProduct.fromJson).toList();
      await saveProducts(items);
    } else if (kind == 'request' && rows.length == 1) {
      await _saveImportedRequest(ImportedRequest.fromJson(rows.single));
    } else {
      throw const FormatException('Talep paketi geçersiz.');
    }
    return rows.length;
  }

  Future<List<Map<String, dynamic>>> _read(String name) async {
    final dir = await _directory();
    final file = File('${dir.path}/$name.json');
    if (!await file.exists()) return [];
    return (jsonDecode(await file.readAsString()) as List)
        .cast<Map<String, dynamic>>();
  }

  Future<void> _write(String name, List<Map<String, Object?>> data) async {
    final dir = await _directory();
    await dir.create(recursive: true);
    final file = File('${dir.path}/$name.json');
    final draft = File('${file.path}.tmp');
    try {
      await draft.writeAsString(jsonEncode(data), flush: true);
      await draft.rename(file.path);
    } finally {
      if (await draft.exists()) await draft.delete();
    }
  }
}
