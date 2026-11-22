import 'dart:io';

import 'package:dekora/editor/dekora_editor_page.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/room_preview.dart';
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
  Future<void> menu(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const Key('designMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('başarısız kayıt başarı göstermez ve editör düzenini korur', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: DekoraEditorPage(designStore: FailingDesignStore())),
    );
    await tester.tap(find.byKey(const Key('catalog-goldenPanel')));
    await tester.pumpAndSettle();
    await menu(tester, 'Tasarımı Kaydet');
    await tester.enterText(
      find.byKey(const Key('designNameField')),
      'Pano deneyi',
    );
    await tester.tap(find.byKey(const Key('confirmSaveDesign')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tasarım kaydedilemedi.'), findsOneWidget);
    expect(find.text('Tasarım kaydedildi.'), findsNothing);
    expect(find.byKey(const Key('goldenPanelImage')), findsOneWidget);
  });

  testWidgets(
    'boş liste, kaydetme, editör yeniden oluşturma ve açıp güncelleme',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      // Real disk roundtrip is covered separately in design_store_test.dart.
      final memoryStore = MemoryDesignStore();
      DesignStore store() => memoryStore;
      await tester.pumpWidget(
        MaterialApp(home: DekoraEditorPage(designStore: store())),
      );
      await menu(tester, 'Kayıtlı Tasarımlar');
      expect(find.text('Henüz kayıtlı tasarım yok.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-goldenPanel')));
      await tester.pumpAndSettle();
      await menu(tester, 'Tasarımı Kaydet');
      await tester.enterText(
        find.byKey(const Key('designNameField')),
        'Pano deneyi',
      );
      await tester.tap(find.byKey(const Key('confirmSaveDesign')));
      await tester.pumpAndSettle();
      expect(find.text('Tasarım kaydedildi.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(home: DekoraEditorPage(designStore: store())),
      );
      await menu(tester, 'Kayıtlı Tasarımlar');
      await tester.tap(find.text('Pano deneyi'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('goldenPanelImage')), findsOneWidget);
      final controller = tester
          .widget<RoomPreview>(find.byType(RoomPreview))
          .controller;
      expect(controller.canUndo, isFalse);
      controller.toggle(DecorItem.led);
      await tester.pump();
      await tester.tap(find.byKey(const Key('undoButton')));
      await tester.pump();
      expect(controller.placementOf(DecorItem.led), isNull);
      await menu(tester, 'Tasarımı Kaydet');
      await tester.tap(find.byKey(const Key('confirmSaveDesign')));
      await tester.pumpAndSettle();
      final records = await tester.runAsync(() => store().list());
      expect(records, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );
}
