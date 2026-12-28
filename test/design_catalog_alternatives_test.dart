import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_review_pages.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uygun alternatif uygulandıktan sonra kayıt aynı düzeni okur', (
    tester,
  ) async {
    final expensive = DecorItem.kinaProducts[4];
    final cheaper = DecorItem.kinaProducts.first;
    final wrongCategory = DecorItem.kinaProducts[12];
    const placement = DecorPlacement(
      x: .4,
      y: .6,
      scale: 1.2,
      opacity: .75,
      tint: 0xff29252a,
      quantity: 2,
    );
    Map<DecorItem, DecorPlacement>? applied;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              applied = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DesignSuggestionsPage(
                    placements: {expensive: placement},
                    alternatives: [cheaper, wrongCategory],
                    roomWidth: 620,
                    roomHeight: 235,
                  ),
                ),
              );
            },
            child: const Text('Aç'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    final budget = find.byType(TextField).at(2);
    await tester.enterText(budget, 'abc');
    await tester.pump();
    expect(find.textContaining('Geçerli bir TL bütçesi'), findsOneWidget);
    await tester.enterText(budget, '6000');
    await tester.pump();
    expect(find.textContaining('Aşılan tutar 2800 TL'), findsOneWidget);
    expect(find.textContaining('alanı aşıyor'), findsOneWidget);
    expect(find.textContaining('Alan aşımı sürüyor.'), findsOneWidget);
    final apply = find.text('Öneriyi Uygula');
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    expect(applied, {cheaper: placement});

    final controller = EditorController()
      ..openDesign({expensive: placement}, [expensive])
      ..applyProposal(applied!);
    addTearDown(controller.dispose);
    final saved = SavedDesign(
      id: '1',
      name: 'Kına',
      placements: controller.placements,
      layerOrder: controller.layerOrder,
    );
    final restored = SavedDesign.fromJson(saved.toJson());
    expect(restored.id, '1');
    expect(restored.placements, hasLength(2));
    expect(restored.placements[cheaper], placement.copyWith(quantity: 1));
    expect(
      restored.placements.keys.every((item) => item.catalogSource == cheaper),
      isTrue,
    );
    expect(restored.layerOrder.first, cheaper);
    expect(knownTotal(restored.placements), 530000);
  });
}
