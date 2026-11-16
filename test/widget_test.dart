import 'dart:typed_data';

import 'package:dekora/app/dekora_app.dart';
import 'package:dekora/ar_experiment/evimde_gor_page.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/editor/room_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> openEditor(WidgetTester tester, {Size? size}) async {
    if (size != null) {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }
    await tester.pumpWidget(const DekoraApp());
  }

  Future<void> tapProduct(WidgetTester tester, String name) async {
    final product = find.byKey(Key('catalog-$name'));
    await tester.ensureVisible(product);
    await tester.pump();
    await tester.tap(product);
    await tester.pump();
  }

  testWidgets('ürünler bağımsız eklenir ve kaldırılır', (tester) async {
    await openEditor(tester);
    await tapProduct(tester, 'curtain');
    await tapProduct(tester, 'led');
    await tapProduct(tester, 'throne');
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    expect(find.byKey(const Key('layer-led')), findsOneWidget);
    expect(find.byKey(const Key('layer-throne')), findsOneWidget);

    await tapProduct(tester, 'led');
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    expect(find.byKey(const Key('layer-led')), findsNothing);
    expect(find.byKey(const Key('layer-throne')), findsOneWidget);
  });

  testWidgets('Evimde Gör yalnızca dekor varken gösterilir', (tester) async {
    await openEditor(tester);
    expect(find.byKey(const Key('viewInRoomButton')), findsNothing);

    await tapProduct(tester, 'curtain');
    expect(find.byKey(const Key('viewInRoomButton')), findsOneWidget);
  });

  testWidgets('AR kompozisyonu oda ve seçim olmadan katman sırasını korur', (
    tester,
  ) async {
    final controller = EditorController()
      ..toggle(DecorItem.throne)
      ..toggle(DecorItem.curtain)
      ..toggle(DecorItem.led);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 360,
          height: 320,
          child: RoomPreview(controller: controller, exportMode: true),
        ),
      ),
    );

    expect(find.byKey(const Key('layer-room')), findsNothing);
    for (final item in ['curtain', 'led', 'throne']) {
      final selection = tester.widget<DecoratedBox>(
        find.byKey(Key('selection-$item')),
      );
      expect((selection.decoration as BoxDecoration).border, isNull);
    }
    final stack = tester.widget<Stack>(find.byKey(const Key('designStack')));
    expect(stack.children.map((child) => child.key).toList(), const [
      Key('layer-curtain'),
      Key('layer-led'),
      Key('layer-throne'),
    ]);
  });

  testWidgets('AR ekranından dönüşte düzen ve geri alma geçmişi korunur', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'curtain');
    await tapProduct(tester, 'led');

    final navigatorContext = tester.element(find.byType(Scaffold).first);
    Navigator.of(navigatorContext).push<void>(
      MaterialPageRoute(
        builder: (_) => EvimdeGorPage(
          compositionPng: Uint8List(0),
          compositionAspectRatio: 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('closeViewInRoom')), findsOneWidget);

    await tester.tap(find.byKey(const Key('closeViewInRoom')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    expect(find.byKey(const Key('layer-led')), findsOneWidget);

    await tester.tap(find.byKey(const Key('undoButton')));
    await tester.pump();
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    expect(find.byKey(const Key('layer-led')), findsNothing);
  });

  testWidgets('tıklama sırası sabit katman sırasını değiştirmez', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'throne');
    await tapProduct(tester, 'led');
    await tapProduct(tester, 'curtain');

    final stack = tester.widget<Stack>(find.byKey(const Key('designStack')));
    expect(stack.children.map((child) => child.key).toList(), const [
      Key('layer-room'),
      Key('layer-curtain'),
      Key('layer-led'),
      Key('layer-throne'),
    ]);
  });

  testWidgets('aynı ürüne tekrar dokunmak kopya üretmeden kaldırır', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'curtain');
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    await tapProduct(tester, 'curtain');
    expect(find.byKey(const Key('layer-curtain')), findsNothing);
  });

  testWidgets('temizle düğmesi bütün dekorları kaldırır', (tester) async {
    await openEditor(tester);
    for (final product in ['curtain', 'led', 'throne']) {
      await tapProduct(tester, product);
    }
    await tester.tap(find.byKey(const Key('clearButton')));
    await tester.pump();

    expect(find.byKey(const Key('layer-room')), findsOneWidget);
    expect(find.byKey(const Key('layer-curtain')), findsNothing);
    expect(find.byKey(const Key('layer-led')), findsNothing);
    expect(find.byKey(const Key('layer-throne')), findsNothing);
  });

  testWidgets('önizlemede dokunulan dekor seçilir ve kaldırılabilir', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'curtain');
    await tapProduct(tester, 'led');

    await tester.tap(find.byKey(const Key('decor-curtain')));
    await tester.pump();
    expect(find.text('Perde seçili'), findsOneWidget);

    final selection = tester.widget<DecoratedBox>(
      find.byKey(const Key('selection-curtain')),
    );
    expect((selection.decoration as BoxDecoration).border, isNotNull);

    final removeButton = find.byKey(const Key('removeSelectedButton'));
    await tester.ensureVisible(removeButton);
    await tester.tap(removeButton);
    await tester.pump();
    expect(find.byKey(const Key('layer-curtain')), findsNothing);
    expect(find.byKey(const Key('layer-led')), findsOneWidget);
  });

  testWidgets('dekor taşınır, sınırda tutulur ve tek adımda geri alınır', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'led');
    final initialCenter = tester.getCenter(find.byKey(const Key('decor-led')));

    await tester.drag(find.byKey(const Key('decor-led')), const Offset(60, 35));
    await tester.pump();
    final movedCenter = tester.getCenter(find.byKey(const Key('decor-led')));
    expect(movedCenter.dx, greaterThan(initialCenter.dx));
    expect(movedCenter.dy, greaterThan(initialCenter.dy));

    await tester.tap(find.byKey(const Key('undoButton')));
    await tester.pump();
    expect(tester.getCenter(find.byKey(const Key('decor-led'))), initialCenter);

    await tester.drag(
      find.byKey(const Key('decor-led')),
      const Offset(-2000, -2000),
    );
    await tester.pump();
    final decorRect = tester.getRect(find.byKey(const Key('decor-led')));
    final previewRect = tester.getRect(find.byKey(const Key('designStack')));
    expect(decorRect.left, greaterThanOrEqualTo(previewRect.left - 0.01));
    expect(decorRect.top, greaterThanOrEqualTo(previewRect.top - 0.01));
  });

  testWidgets('kaydırıcı oranı koruyarak boyutlandırır ve geri alınır', (
    tester,
  ) async {
    await openEditor(tester);
    await tapProduct(tester, 'throne');
    final initialRect = tester.getRect(find.byKey(const Key('decor-throne')));
    final initialRatio = initialRect.width / initialRect.height;

    final scaleSlider = find.byKey(const Key('scaleSlider'));
    await tester.ensureVisible(scaleSlider);
    await tester.drag(scaleSlider, const Offset(80, 0));
    await tester.pump();
    final scaledRect = tester.getRect(find.byKey(const Key('decor-throne')));
    expect(scaledRect.width, greaterThan(initialRect.width));
    expect(scaledRect.width / scaledRect.height, closeTo(initialRatio, 0.01));
    expect(find.textContaining('gerçek santimetre'), findsOneWidget);

    await tester.tap(find.byKey(const Key('undoButton')));
    await tester.pump();
    final restoredRect = tester.getRect(find.byKey(const Key('decor-throne')));
    expect(restoredRect.size, initialRect.size);
  });

  testWidgets('taşıma ve boyutlandırma katman sırasını değiştirmez', (
    tester,
  ) async {
    await openEditor(tester);
    for (final product in ['throne', 'curtain', 'led']) {
      await tapProduct(tester, product);
    }
    await tester.drag(
      find.byKey(const Key('decor-curtain')),
      const Offset(20, 30),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('decor-led')));
    await tester.pump();
    final scaleSlider = find.byKey(const Key('scaleSlider'));
    await tester.ensureVisible(scaleSlider);
    await tester.drag(scaleSlider, const Offset(30, 0));
    await tester.pump();

    final stack = tester.widget<Stack>(find.byKey(const Key('designStack')));
    expect(stack.children.map((child) => child.key).toList(), const [
      Key('layer-room'),
      Key('layer-curtain'),
      Key('layer-led'),
      Key('layer-throne'),
    ]);
  });

  testWidgets('Samsung A50 benzeri küçük ekranda taşma oluşmaz', (
    tester,
  ) async {
    await openEditor(tester, size: const Size(360, 740));
    for (final product in ['curtain', 'led', 'throne']) {
      await tapProduct(tester, product);
    }

    expect(tester.takeException(), isNull);
    expect(find.text('Dekor kataloğu'), findsOneWidget);
    expect(find.byKey(const Key('layer-throne')), findsOneWidget);
  });
}
