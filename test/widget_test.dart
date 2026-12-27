import 'dart:io';

import 'package:dekora/app/dekora_app.dart';
import 'package:dekora/ar_experiment/evimde_gor_page.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/editor/room_preview.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:dekora/room_analysis/room_analysis_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  RoomAnalysis roomResult({
    String analysisId = '123456789012345678901234567890ab',
    bool hasWallMask = true,
  }) {
    final image = File('assets/decor/03_altin_pano_first.png')
        .readAsBytesSync();
    return RoomAnalysis(
      analysisId: analysisId,
      size: const Size(300, 200),
      photo: image,
      wallMask: hasWallMask ? image : null,
      floorMask: image,
      detections: const [],
    );
  }

  Future<void> openEditor(WidgetTester tester, {Size? size}) async {
    size ??= const Size(360, 740);
    {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }
    await tester.pumpWidget(const DekoraApp());
  }

  Future<void> tapProduct(WidgetTester tester, String name) async {
    final category = switch (name) {
      'led' => 'LED',
      'throne' => 'Taht',
      'goldenPanel' => 'Diğer',
      _ => 'Fon Perde',
    };
    final tab = find.text(category).first;
    final tabs = find
        .ancestor(of: tab, matching: find.byType(Scrollable))
        .first;
    await tester.ensureVisible(tabs);
    await tester.scrollUntilVisible(
      tab,
      category == 'Fon Perde' ? -100 : 100,
      scrollable: tabs,
    );
    await tester.tap(tab);
    await tester.pumpAndSettle();
    final product = find.byKey(Key('catalog-$name'));
    await tester.ensureVisible(product);
    await tester.pump();
    await tester.tap(product);
    await tester.pump();
    final scene = find.byKey(const Key('designStack'));
    if (scene.evaluate().isNotEmpty) await tester.ensureVisible(scene);
    await tester.pump();
  }

  testWidgets('tasarım menüsü mekân fotoğrafı ekranını açar', (tester) async {
    await openEditor(tester, size: const Size(360, 740));
    await tester.tap(find.text('Akıllı Öneriler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mekânını Ekle').last);
    await tester.pumpAndSettle();

    expect(find.text('Galeriden Seç'), findsOneWidget);
    final analyze = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Mekânı Analiz Et'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );
    expect(analyze.onPressed, isNull);
  });

  testWidgets('eksik maske açıklanır ve orijinal fotoğraf aktarılır', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final analysis = roomResult(hasWallMask: false);
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final result = Navigator.of(tester.element(find.byType(Scaffold)))
        .push<RoomDesignBackground>(
          MaterialPageRoute<RoomDesignBackground>(
            builder: (_) => RoomAnalysisPage(analysis: analysis),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eşyalar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bu Mekânla Tasarla'), 180);
    await tester.tap(find.text('Bu Mekânla Tasarla'));
    await tester.pumpAndSettle();
    expect(
      find.text('Eşyalar güvenilir biçimde kaldırılamadı'),
      findsOneWidget,
    );
    await tester.tap(find.text('Orijinal Fotoğrafla Devam Et'));
    await tester.pumpAndSettle();
    final background = (await result)!;
    expect(background.analysis, same(analysis));
    expect(background.photo, same(analysis.photo));
  });

  testWidgets('editör oda fotoğrafını değiştirirken dekorları korur', (
    tester,
  ) async {
    await openEditor(tester, size: const Size(360, 740));
    await tapProduct(tester, 'curtain');
    await tapProduct(tester, 'led');
    final controller = tester
        .widget<RoomPreview>(find.byType(RoomPreview))
        .controller;
    final initialPlacements = controller.placements;
    const background = Key('layer-room-photo');

    for (final analysis in [
      roomResult(),
      roomResult(analysisId: '223456789012345678901234567890ab'),
    ]) {
      await tester.tap(find.text('Akıllı Öneriler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mekânını Ekle').last);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Galeriden Seç')))
          .pop(RoomDesignBackground(analysis, analysis.photo));
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byKey(background));
      final resize = image.image as ResizeImage;
      expect((resize.imageProvider as MemoryImage).bytes, same(analysis.photo));
      expect(image.fit, BoxFit.contain);
      final preview = tester.widget<RoomPreview>(find.byType(RoomPreview));
      expect(preview.controller, same(controller));
      expect(preview.controller.placements, initialPlacements);
      expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
      expect(find.byKey(const Key('layer-led')), findsOneWidget);
    }
  });

  testWidgets('Yerel önizleme reddedilince orijinal analiz 05’e aktarılır', (
    tester,
  ) async {
    final analysis = roomResult();
    await http.runWithClient(
      () async {
        await tester.binding.setSurfaceSize(const Size(360, 740));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(const MaterialApp(home: Scaffold()));
        final result = Navigator.of(tester.element(find.byType(Scaffold)))
            .push<RoomDesignBackground>(
              MaterialPageRoute(
                builder: (_) => RoomAnalysisPage(
                  analysis: analysis,
                  serviceBase: Uri.parse('http://test'),
                ),
              ),
            );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eşyalar'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Bu Mekânla Tasarla'), 180);
        await tester.tap(find.text('Bu Mekânla Tasarla'));
        await tester.pumpAndSettle();
        expect(find.text('Odayı Boşalt'), findsNothing);
        await tester.tap(find.text('Orijinal Fotoğrafla Devam Et'));
        await tester.pumpAndSettle();
        final background = (await result)!;
        expect(background.analysis, same(analysis));
        expect(background.photo, same(analysis.photo));
      },
      () => MockClient((request) async {
        expect(
          request.url.path,
          '/analyses/${analysis.analysisId}/empty-room-local',
        );
        return http.Response('{"detail":"Güvenilir sonuç yok."}', 422);
      }),
    );
  });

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
          child: RoomPreview(
            controller: controller,
            exportMode: true,
            roomPhoto: roomResult().photo,
            roomPhotoLabel: generatedRoomPreviewLabel,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('layer-room')), findsNothing);
    expect(find.byKey(const Key('layer-room-photo')), findsNothing);
    expect(find.text(generatedRoomPreviewLabel), findsNothing);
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
          compositionPng: roomResult().photo,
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

    tester.widget<RoomPreview>(find.byType(RoomPreview)).controller.undo();
    await tester.pump();
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
    expect(find.byKey(const Key('layer-led')), findsNothing);
  });

  testWidgets('tıklama sırası sabit katman sırasını değiştirmez', (
    tester,
  ) async {
    await openEditor(tester);
    const curtain = 'sample-curtain-black';
    Future<void> pickProduct(String product) async {
      final category = switch (product) {
        curtain => 'Fon Perde',
        'led' => 'LED',
        _ => 'Taht',
      };
      final tab = find.widgetWithText(FilledButton, category);
      await tester.ensureVisible(tab);
      await tester.pumpAndSettle();
      await tester.tap(tab);
      await tester.pumpAndSettle();
      await tapProduct(tester, product);
    }

    const expectedOrder = [
      Key('layer-room'),
      Key('layer-sample-curtain-black'),
      Key('layer-led'),
      Key('layer-throne'),
    ];
    await pickProduct('throne');
    for (final order in const [
      ['led', curtain],
      [curtain, 'led'],
    ]) {
      for (final product in order) {
        await pickProduct(product);
      }
      final stack = tester.widget<Stack>(find.byKey(const Key('designStack')));
      expect(stack.children.map((child) => child.key), expectedOrder);
      for (final product in order) {
        await pickProduct(product);
      }
    }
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
    await tester.tap(find.text('Akıllı Öneriler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menü'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('clearButton')));
    await tester.pumpAndSettle();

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
    expect(
      tester
          .widget<RoomPreview>(find.byType(RoomPreview))
          .controller
          .selectedItem,
      DecorItem.curtain,
    );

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

    tester.widget<RoomPreview>(find.byType(RoomPreview)).controller.undo();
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

    await tester.ensureVisible(find.text('Boyut'));
    await tester.tap(find.text('Boyut'));
    await tester.pumpAndSettle();
    final scaleSlider = find.byKey(const Key('scaleSlider'));
    await tester.ensureVisible(scaleSlider);
    await tester.drag(scaleSlider, const Offset(80, 0));
    await tester.pump();
    Navigator.of(tester.element(scaleSlider)).pop();
    await tester.pumpAndSettle();
    final scaledRect = tester.getRect(find.byKey(const Key('decor-throne')));
    expect(scaledRect.width, greaterThan(initialRect.width));
    expect(scaledRect.width / scaledRect.height, closeTo(initialRatio, 0.01));

    tester.widget<RoomPreview>(find.byType(RoomPreview)).controller.undo();
    await tester.pump();
    final restoredRect = tester.getRect(find.byKey(const Key('decor-throne')));
    expect(restoredRect.size, initialRect.size);
  });

  testWidgets('taşıma ve boyutlandırma katman sırasını değiştirmez', (
    tester,
  ) async {
    await openEditor(tester);
    final controller = tester
        .widget<RoomPreview>(find.byType(RoomPreview))
        .controller;
    for (final item in [DecorItem.throne, DecorItem.curtain, DecorItem.led]) {
      controller.toggle(item);
    }
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('decor-curtain')),
      const Offset(20, 30),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('decor-led')));
    await tester.pump();
    await tester.ensureVisible(find.text('Boyut'));
    await tester.tap(find.text('Boyut'));
    await tester.pumpAndSettle();
    final scaleSlider = find.byKey(const Key('scaleSlider'));
    await tester.ensureVisible(scaleSlider);
    await tester.drag(scaleSlider, const Offset(30, 0));
    await tester.pump();
    Navigator.of(tester.element(scaleSlider)).pop();
    await tester.pumpAndSettle();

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
    expect(find.text('Taht'), findsWidgets);
    expect(find.byKey(const Key('layer-throne')), findsOneWidget);
  });
}
