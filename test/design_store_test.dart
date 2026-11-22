import 'dart:io';

import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  setUp(
    () async => directory = await Directory.systemTemp.createTemp(
      'dekora-design-test-',
    ),
  );
  tearDown(() async => directory.delete(recursive: true));

  SavedDesign design(String name, double x) => SavedDesign(
    id: '12345',
    name: name,
    placements: {
      DecorItem.goldenPanel: DecorPlacement(x: x, y: 0.45, scale: 1.2),
      DecorItem.curtain: const DecorPlacement(x: 0.5, y: 0.3),
    },
    layerOrder: DecorItem.values,
  );

  test(
    'disk kaydı yeni depo ve controller ile açılır; güncelleme kopya üretmez',
    () async {
      final store = DesignStore(directory: () async => directory);
      expect(await store.list(), isEmpty);
      await store.save(design('İlk ad', 0.72));
      await store.save(design('Güncellenen ad', 0.67));
      // A completely new store reads real disk bytes, no in-memory cache.
      final reopened = DesignStore(
        directory: () async => Directory(directory.path),
      );
      final records = await reopened.list();
      expect(records, hasLength(1));
      expect(records.single.name, 'Güncellenen ad');
      expect(
        records.single.placements[DecorItem.goldenPanel],
        const DecorPlacement(x: 0.67, y: 0.45, scale: 1.2),
      );
      expect(records.single.layerOrder, DecorItem.values);
      final controller = EditorController()..toggle(DecorItem.led);
      addTearDown(controller.dispose);
      controller.openDesign(
        records.single.placements,
        records.single.layerOrder,
      );
      expect(controller.canUndo, isFalse);
      controller.select(DecorItem.goldenPanel);
      controller.beginInteraction(DecorItem.goldenPanel);
      controller.moveTo(DecorItem.goldenPanel, x: 0.4, y: 0.5);
      controller.endInteraction();
      controller.undo();
      expect(controller.placements, records.single.placements);
      controller.select(DecorItem.goldenPanel);
      controller.removeSelected();
      controller.undo();
      expect(controller.placements, records.single.placements);
    },
  );

  test('yazma hatası bildirilir; önceki kayıt korunur', () async {
    final store = DesignStore(directory: () async => directory);
    await store.save(design('Korunan', 0.72));
    // A directory occupying the temporary-file path simulates an I/O failure.
    await Directory('${directory.path}/12345.json.tmp').create();
    await expectLater(
      store.save(design('Başarısız', 0.5)),
      throwsA(isA<FileSystemException>()),
    );
    expect((await store.list()).single.name, 'Korunan');
  });

  test('bozuk kayıt okunmuş gibi gösterilmez veya sessizce silinmez', () async {
    final file = File('${directory.path}/12345.json');
    await file.writeAsString('{broken');
    final store = DesignStore(directory: () async => directory);
    await expectLater(store.list(), throwsA(isA<FormatException>()));
    expect(await file.readAsString(), '{broken');
  });
}
