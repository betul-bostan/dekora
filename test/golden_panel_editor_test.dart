import 'package:dekora/app/dekora_app.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/room_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'gerçek pano bağımsız taşınır, ölçeklenir, silinir ve geri alınır',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const DekoraApp());
      final controller = tester
          .widget<RoomPreview>(find.byType(RoomPreview))
          .controller;
      for (final item in [DecorItem.led, DecorItem.curtain, DecorItem.throne]) {
        controller.toggle(item);
      }
      await tester.pumpAndSettle();
      final original = Map.of(controller.placements);
      final tab = find.text('Diğer');
      await Scrollable.ensureVisible(tester.element(tab), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(tab);
      await tester.pumpAndSettle();
      final panel = find.byKey(const Key('catalog-goldenPanel'));
      await Scrollable.ensureVisible(tester.element(panel), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(panel);
      await tester.pumpAndSettle();
      final image = tester.widget<Image>(
        find.byKey(const Key('goldenPanelImage')),
      );
      expect(
        (image.image as AssetImage).assetName,
        DecorItem.goldenPanel.assetPath,
      );
      expect(find.textContaining('Kasyap'), findsOneWidget);
      final decor = find.byKey(const Key('decor-goldenPanel'));
      await tester.ensureVisible(decor);
      await tester.pump();
      final initial = tester.getRect(decor);
      expect(initial.width / initial.height, closeTo(320 / 495, 0.0001));
      controller.beginInteraction(DecorItem.goldenPanel);
      controller.moveTo(DecorItem.goldenPanel, x: .65, y: .55);
      controller.endInteraction();
      await tester.pump();
      expect(tester.getRect(decor).center, isNot(initial.center));
      controller.undo();
      await tester.pump();
      expect(tester.getRect(decor), initial);
      await tester.ensureVisible(find.text('Boyut'));
      await tester.tap(find.text('Boyut'));
      await tester.pumpAndSettle();
      final slider = find.byKey(const Key('scaleSlider'));
      await tester.ensureVisible(slider);
      await tester.drag(slider, const Offset(65, 0));
      await tester.pump();
      Navigator.of(tester.element(slider)).pop();
      await tester.pumpAndSettle();
      final scaled = tester.getRect(decor);
      expect(scaled.width, greaterThan(initial.width));
      expect(scaled.width / scaled.height, closeTo(320 / 495, 0.0001));
      controller.undo();
      await tester.pump();
      expect(tester.getRect(decor).size, initial.size);
      // Select another object, then select the actual PNG in the preview.
      controller.select(DecorItem.curtain);
      await tester.pump();
      await tester.ensureVisible(decor);
      await tester.pump();
      await tester.tap(decor);
      await tester.pump();
      expect(controller.selectedItem, DecorItem.goldenPanel);
      final remove = find.byKey(const Key('removeSelectedButton'));
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pump();
      expect(find.byKey(const Key('goldenPanelImage')), findsNothing);
      controller.undo();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('goldenPanelImage')), findsOneWidget);
      for (final entry in original.entries) {
        expect(controller.placementOf(entry.key), entry.value);
      }
      final stack = tester.widget<Stack>(find.byKey(const Key('designStack')));
      expect(stack.children.map((child) => child.key), const [
        Key('layer-room'),
        Key('layer-curtain'),
        Key('layer-led'),
        Key('layer-throne'),
        Key('layer-goldenPanel'),
      ]);
      expect(tester.takeException(), isNull);
    },
  );
}
