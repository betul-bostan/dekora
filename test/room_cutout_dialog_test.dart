import 'dart:convert';

import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/editor/regional_decor_color.dart';
import 'package:dekora/room_analysis/guided_cutout_dialog.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:dekora/room_analysis/room_analysis_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Müşteri parça ekleme penceresinde iki bölge çizebilir', (
    tester,
  ) async {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a7aQAAAAASUVORK5CYII=';
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: RoomAnalysisPage(
          analysis: RoomAnalysis(
            analysisId: '0123456789abcdef0123456789abcdef',
            size: const Size(1448, 1086),
            photo: base64Decode(png),
            wallMask: null,
            floorMask: null,
            detections: const [],
          ),
          serviceBase: Uri.parse('http://127.0.0.1:8767'),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Sonucu Düzelt'));
    await tester.tap(find.text('Sonucu Düzelt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parça Ekle'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final editor = find.byType(GuidedCutoutDialog);
    final frame = tester.getRect(
      find.descendant(of: editor, matching: find.byType(Image)),
    );
    final submit = find.widgetWithText(TextButton, 'SAM ile Kesiti Bul');
    expect(tester.widget<TextButton>(submit).onPressed, isNull);
    await tester.dragFrom(
      frame.topLeft + const Offset(16, 16),
      const Offset(72, 45),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(
      frame.topLeft + const Offset(100, 65),
      const Offset(64, 48),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(submit).onPressed, isNotNull);
    expect(
      find.descendant(of: editor, matching: find.byType(Positioned)),
      findsNWidgets(2),
    );
  });
  testWidgets('Uygula onaylı SAM kutusunu gösterir ve editöre taşır', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAHElEQVR42mPMllFjQAYsDAwM/9EFGJEFmBjQAABdzAG5zPjLBgAAAABJRU5ErkJggg==',
    );
    final cutout = RoomCutout(
      '0123456789ab-1122334455667788',
      const Rect.fromLTRB(.2, .25, .65, .55),
      png,
      name: 'Çapraz Tül',
    );
    final analysis = RoomAnalysis(
      analysisId: '0123456789abcdef0123456789abcdef',
      size: const Size(1448, 1086),
      photo: png,
      wallMask: null,
      floorMask: null,
      detections: const [
        RoomDetection('Koltuk', Rect.fromLTWH(300, 500, 200, 150)),
      ],
      cutouts: [cutout],
      approvedCutoutIds: const {},
    );
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Scaffold()),
    );
    final result = navigator.currentState!.push<RoomDesignBackground>(
      MaterialPageRoute(builder: (_) => RoomAnalysisPage(analysis: analysis)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Çapraz Tül'), findsNothing);
    await tester.tap(find.text('Eşyalar'));
    await tester.ensureVisible(find.text('Sonucu Düzelt'));
    await tester.tap(find.text('Sonucu Düzelt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çapraz Tül'));
    await tester.tap(find.text('Uygula'));
    await tester.pumpAndSettle();
    expect(find.text('Çapraz Tül'), findsOneWidget);
    expect(find.text('Koltuk'), findsNothing);

    await tester.ensureVisible(find.text('Bu Mekânla Tasarla'));
    await tester.tap(find.text('Bu Mekânla Tasarla'));
    await tester.pumpAndSettle();
    final background = (await result)!;
    expect(background.photo, same(png));
    expect(background.analysis.analysisId, analysis.analysisId);
    expect(background.analysis.approvedCutouts.single, same(cutout));
  });

  test(
    'Onaylı SAM katmanı konumunu, maskesini ve rengini yerel kayıtta korur',
    () {
      const analysisId = '0123456789abcdef0123456789abcdef';
      const candidateId = '0123456789ab-1122334455667788';
      const bounds = Rect.fromLTRB(.15, .2, .85, .6);
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAHElEQVR42mPMllFjQAYsDAwM/9EFGJEFmBjQAABdzAG5zPjLBgAAAABJRU5ErkJggg==',
      );
      final jpeg = base64Decode(
        '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjL/wAARCAAEAAQDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAf/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAABAb/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCagDqR/9k=',
      );
      final analysis = RoomAnalysis(
        analysisId: analysisId,
        size: const Size(4, 4),
        photo: jpeg,
        wallMask: null,
        floorMask: null,
        detections: const [],
        cutouts: [RoomCutout(candidateId, bounds, png, name: 'Kına Perdesi')],
        approvedCutoutIds: {candidateId},
      );
      const tint = 0xffeee0be;
      final item = DecorItem.photoCutout(
        candidateId,
        png,
        bounds.width / bounds.height,
        photoBounds: bounds,
        sourceAnalysisId: analysisId,
        label: analysis.approvedCutouts.single.name,
      );
      final editor = EditorController()..attachPhotoCutouts(analysisId, [item]);
      addTearDown(editor.dispose);
      expect(editor.selectedItem, item);
      expect(supportsDecorColor(editor.selectedItem!), isTrue);
      expect(editor.placementOf(item)?.x, closeTo(.5, 1e-9));
      expect(editor.placementOf(item)?.y, closeTo(.4, 1e-9));
      editor.personalize(item, tint: tint, opacity: 1);
      final design = SavedDesign(
        id: '1',
        name: 'Perde',
        placements: editor.placements,
        layerOrder: editor.layerOrder,
        localBackground: RoomDesignBackground(analysis, jpeg),
      );
      expect(design.toJson(), isNot(contains('localRoom')));
      final restored = SavedDesign.fromJson(
        jsonDecode(jsonEncode(design.toJson(includeLocalPhoto: true)))
            as Map<String, dynamic>,
      );
      expect(restored.localBackground?.analysis.analysisId, analysisId);
      expect(restored.localBackground?.photo, jpeg);
      final restoredItem = restored.placements.keys.single;
      expect(restoredItem.photoBounds, bounds);
      expect(restoredItem.label, 'Kına Perdesi');
      expect(restoredItem.cutoutPng, png);
      expect(restored.placements[restoredItem]?.tint, tint);
      editor.attachPhotoCutouts('fedcba9876543210fedcba9876543210', []);
      expect(editor.placementOf(item), isNull);
      editor.undo();
      expect(editor.placementOf(item), isNull);
    },
  );
}
