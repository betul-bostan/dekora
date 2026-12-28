import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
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

  test('özgün ve boş mekân diskten maskeleriyle yeniden açılır', () async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAHElEQVR42mPMllFjQAYsDAwM/9EFGJEFmBjQAABdzAG5zPjLBgAAAABJRU5ErkJggg==',
    );
    final jpeg = Uint8List.fromList([255, 216, 255, 1]);
    const detection = RoomDetection('Perde', Rect.fromLTWH(0, 0, 4, 4));
    final part = RoomCutout(
      'part',
      const Rect.fromLTWH(0, 0, .5, .5),
      png,
      removalMask: 'korunan-maske',
    );
    final analysis = RoomAnalysis(
      analysisId: '0123456789abcdef0123456789abcdef',
      size: const Size(4, 4),
      photo: jpeg,
      wallMask: png,
      floorMask: png,
      detections: const [detection],
      curtainStatus: 'found',
      curtain: RoomCurtain(
        detection.bounds,
        detection,
        png,
        Uint8List(16)..[0] = 255,
        shadow: 1,
        midtone: 80,
        highlight: 200,
        sourceBurgundy: true,
      ),
      cutouts: [part],
      approvedCutoutIds: const {},
    );
    final store = DesignStore(directory: () async => directory);
    for (final generated in [false, true]) {
      final saved = SavedDesign(
        id: '42',
        name: 'Oda',
        placements: {
          DecorItem.led: const DecorPlacement(
            x: .2,
            y: .5,
            scale: 1.2,
            tint: 0xff001122,
          ),
        },
        layerOrder: DecorItem.values,
        localBackground: RoomDesignBackground(
          analysis,
          generated ? png : jpeg,
          generated: generated,
          widthCm: 300,
        ),
        localCurtainTint: 0xff654321,
      );
      expect(saved.toJson(), isNot(contains('localRoom')));
      await store.save(saved);
      final reopened = (await DesignStore(
        directory: () async => directory,
      ).list()).single;
      final room = reopened.localBackground!;
      expect(reopened.placements, saved.placements);
      expect(reopened.localCurtainTint, saved.localCurtainTint);
      expect(room.generated, generated);
      expect(room.photo, generated ? png : jpeg);
      expect(identical(room.photo, room.analysis.photo), !generated);
      expect(room.widthCm, 300);
      expect(room.analysis.photo, jpeg);
      expect(room.analysis.wallMask, png);
      expect(room.analysis.floorMask, png);
      expect(room.analysis.curtainStatus, 'found');
      expect(room.analysis.curtain!.contains(const Offset(.5, .5)), isTrue);
      expect(room.analysis.detections.single.bounds, detection.bounds);
      expect(room.analysis.cutouts.single.removalMask, part.removalMask);
      expect(room.analysis.approvedCutouts, isEmpty);
    }
  });

  test('silme yalnız seçilen tasarım dosyasını kaldırır', () async {
    final store = DesignStore(directory: () async => directory);
    await store.save(design('Silinecek', .5));
    await store.save(
      SavedDesign(
        id: '2',
        name: 'Korunacak',
        placements: {},
        layerOrder: DecorItem.values,
      ),
    );
    await expectLater(store.delete('../2'), throwsFormatException);
    await store.delete('12345');
    expect(
      (await DesignStore(directory: () async => directory).list()).single.id,
      '2',
    );
  });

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
