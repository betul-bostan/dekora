import 'dart:io';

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
}

void main() {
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
