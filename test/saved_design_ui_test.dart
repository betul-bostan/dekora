import 'dart:io';
import 'dart:convert';

import 'package:dekora/editor/catalog_product.dart';
import 'package:dekora/editor/design_review_pages.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';

import 'package:dekora/editor/dekora_editor_page.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/room_preview.dart';
import 'package:dekora/editor/saved_designs_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingDesignStore extends DesignStore {
  @override
  Future<void> save(SavedDesign design) async =>
      throw const FileSystemException('Test failure');
  @override
  Future<List<SavedDesign>> list() async => [];
}

class MemoryDesignStore extends DesignStore {
  final Map<String, SavedDesign> records = {};
  @override
  Future<void> save(SavedDesign design) async => records[design.id] = design;
  @override
  Future<List<SavedDesign>> list() async => records.values.toList();
  @override
  Future<void> delete(String id) async {
    records.remove(id);
  }
}

void main() {
  testWidgets('oda fotoğrafı SAM parçası olmadan da kaydedilir', (
    tester,
  ) async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAHElEQVR42mPMllFjQAYsDAwM/9EFGJEFmBjQAABdzAG5zPjLBgAAAABJRU5ErkJggg==',
    );
    final analysis = RoomAnalysis(
      analysisId: '0123456789abcdef0123456789abcdef',
      size: const Size(4, 4),
      photo: png,
      wallMask: png,
      floorMask: png,
      detections: const [],
    );
    final background = RoomDesignBackground(analysis, png);
    final store = MemoryDesignStore();
    await tester.pumpWidget(
      MaterialApp(
        home: DekoraEditorPage(background: background, designStore: store),
      ),
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('designNameField')), 'Oda');
    await tester.tap(find.byKey(const Key('confirmSaveDesign')));
    await tester.pumpAndSettle();
    expect((await store.list()).single.localBackground, same(background));
  });

  testWidgets('silme onayı ve vazgeçme kartı doğru günceller', (tester) async {
    final store = MemoryDesignStore();
    for (final id in ['1', '2']) {
      await store.save(
        SavedDesign(
          id: id,
          name: 'Kayıt $id',
          placements: {},
          layerOrder: DecorItem.values,
        ),
      );
    }
    await tester.pumpWidget(MaterialApp(home: SavedDesignsPage(store: store)));
    await tester.pumpAndSettle();
    final delete = find.descendant(
      of: find.byKey(const Key('saved-design-1')),
      matching: find.byTooltip('Tasarımı sil'),
    );
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(
      find.text('Bu tasarımı silmek istediğinizden emin misiniz?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt 1'), findsOneWidget);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt 1'), findsNothing);
    expect(find.text('Kayıt 2'), findsOneWidget);
  });

  testWidgets('A50 boyutunda Adet aracı toplamı ve stok sınırını korur', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final product = CatalogProduct(
      id: 'p12345678901',
      name: 'Sandalye',
      event: 'Kına',
      category: 'Diğer',
      png: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAHElEQVR42mPMllFjQAYsDAwM/9EFGJEFmBjQAABdzAG5zPjLBgAAAABJRU5ErkJggg==',
      ),
      aspectRatio: 1,
      price: 15000,
      width: 50,
      height: 80,
      stock: 2,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DekoraEditorPage(event: 'Kına', products: [product]),
      ),
    );
    final controller = tester
        .widget<RoomPreview>(find.byType(RoomPreview))
        .controller;
    final item = DecorItem.catalog(product);
    controller.toggle(item);
    await tester.pumpAndSettle();
    final labels = ['Renk', 'Boyut', 'Adet', 'Sil'];
    final tools = labels.map((label) => find.text(label)).toList();
    await tester.ensureVisible(tools[2]);
    await tester.pumpAndSettle();
    final boxes = tools
        .map(
          (tool) => tester.getRect(
            find
                .ancestor(
                  of: tool,
                  matching: find.byWidgetPredicate(
                    (widget) => widget is OutlinedButton,
                  ),
                )
                .first,
          ),
        )
        .toList();
    for (final box in boxes) {
      expect(box.width, closeTo(boxes.first.width, .001));
      expect(box.height, closeTo(boxes.first.height, .001));
    }
    for (var i = 1; i < boxes.length; i++) {
      expect(boxes[i].left, greaterThan(boxes[i - 1].left));
    }
    await tester.tap(tools[2]);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Adedi artır'));
    await tester.pumpAndSettle();
    expect(controller.quantityOf(item), 2);
    final copy = controller.instancesOf(item).last;
    expect(copy.instanceId, isNotNull);
    expect(find.byKey(Key('layer-${copy.name}')), findsOneWidget);
    expect(
      controller.placementOf(copy)!.x,
      isNot(controller.placementOf(item)!.x),
    );
    expect(knownTotal(controller.placements), 30000);
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton && widget.tooltip == 'Adedi artır',
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Bitti'));
    await tester.pumpAndSettle();
    expect(find.text('300 TL'), findsWidgets);
    await tester.tap(find.text('Adet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Adedi azalt'));
    await tester.pumpAndSettle();
    expect(knownTotal(controller.placements), 15000);
    expect(tester.takeException(), isNull);
  });

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
  }

  Future<void> addCurtain(WidgetTester tester) async {
    final curtain = find.byKey(const Key('catalog-curtain'));
    await tester.ensureVisible(curtain);
    await tester.pumpAndSettle();
    await tester.tap(curtain);
    await tester.pumpAndSettle();
  }

  Widget designHome(DesignStore store) => MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Column(
          children: [
            TextButton(
              onPressed: () async {
                final design = await Navigator.of(context).push<SavedDesign>(
                  MaterialPageRoute(
                    builder: (_) => SavedDesignsPage(store: store),
                  ),
                );
                if (design != null && context.mounted) {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => DekoraEditorPage(
                        designStore: store,
                        initialDesign: design,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Tasarımlarım'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => DekoraEditorPage(designStore: store),
                ),
              ),
              child: const Text('Yeni Tasarım'),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('başarısız kayıt başarı göstermez ve editör düzenini korur', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: DekoraEditorPage(designStore: FailingDesignStore())),
    );
    await addCurtain(tester);
    await save(tester);
    await tester.enterText(
      find.byKey(const Key('designNameField')),
      'Perde deneyi',
    );
    await tester.tap(find.byKey(const Key('confirmSaveDesign')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tasarım kaydedilemedi.'), findsOneWidget);
    expect(find.text('Tasarım kaydedildi.'), findsNothing);
    expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
  });

  testWidgets(
    'boş liste, kaydetme, editör yeniden oluşturma ve açıp güncelleme',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      // Real disk roundtrip is covered separately in design_store_test.dart.
      final memoryStore = MemoryDesignStore();
      DesignStore store() => memoryStore;
      await tester.pumpWidget(designHome(store()));
      await tester.tap(find.text('Tasarımlarım'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz kayıtlı tasarım yok.'), findsOneWidget);
      Navigator.of(tester.element(find.byType(SavedDesignsPage))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni Tasarım'));
      await tester.pumpAndSettle();
      await addCurtain(tester);
      await save(tester);
      await tester.enterText(
        find.byKey(const Key('designNameField')),
        'Perde deneyi',
      );
      await tester.tap(find.byKey(const Key('confirmSaveDesign')));
      await tester.pumpAndSettle();
      expect(find.text('Tasarım kaydedildi.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(designHome(store()));
      await tester.tap(find.text('Tasarımlarım'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Düzenle'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('layer-curtain')), findsOneWidget);
      final controller = tester
          .widget<RoomPreview>(find.byType(RoomPreview))
          .controller;
      expect(controller.canUndo, isFalse);
      controller.toggle(DecorItem.led);
      await tester.pump();
      controller.undo();
      await tester.pump();
      expect(controller.placementOf(DecorItem.led), isNull);
      await save(tester);
      await tester.tap(find.byKey(const Key('confirmSaveDesign')));
      await tester.pumpAndSettle();
      final records = await tester.runAsync(() => store().list());
      expect(records, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );
}
