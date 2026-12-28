import 'package:dekora/editor/catalog_product.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_review_pages.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('180 varsayılan ürünün fiyatı, boyutu ve tasarım toplamı', () async {
    final catalogs = {
      'Kına': DecorItem.kinaProducts,
      'Söz / Nişan': DecorItem.engagementProducts,
      'Düğün': DecorItem.weddingProducts,
      'Bride': DecorItem.brideProducts,
      'Doğum Günü': DecorItem.birthdayProducts,
      'Cinsiyet Partisi': DecorItem.genderRevealProducts,
    };
    const limits = {
      'Fon Perde': (2000, 4500),
      'Çiçek': (750, 6000),
      'Balon': (500, 3500),
      'LED': (750, 2500),
      'Taht': (1500, 5000),
    };
    const dimensionLimits = {
      'Fon Perde': (200, 450, 200, 300),
      'Çiçek': (40, 250, 30, 250),
      'Balon': (40, 350, 60, 300),
      'LED': (40, 200, 30, 230),
      'Taht': (60, 220, 70, 180),
    };
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    final ids = <String>{};
    expect(catalogs.keys, unorderedEquals(eventNames));
    for (final entry in catalogs.entries) {
      final items = entry.value;
      expect(items, hasLength(30), reason: entry.key);
      expect(
        items.map((item) => item.catalogCategory).toSet(),
        unorderedEquals(limits.keys),
      );
      for (final category in limits.entries) {
        final products = items.where(
          (item) => item.catalogCategory == category.key,
        );
        expect(
          products,
          hasLength(6),
          reason: '${entry.key} / ${category.key}',
        );
        expect(
          products.map((item) => item.unitPrice).toSet().length,
          greaterThan(1),
        );
        expect(
          products.map((item) => (item.widthCm, item.heightCm)).toSet().length,
          greaterThan(1),
        );
        final (minW, maxW, minH, maxH) = dimensionLimits[category.key]!;
        for (final item in products) {
          final (min, max) = category.value;
          expect(ids.add(item.name), isTrue, reason: item.name);
          expect(item.hasEstimatedPrice, isTrue);
          expect(item.product, isNull);
          expect(assets, contains(item.assetPath));
          expect(item.unitPrice, inInclusiveRange(min * 100, max * 100));
          expect(item.unitPrice! % 5000, 0);
          expect(item.hasEstimatedDimensions, isTrue, reason: item.name);
          expect(item.widthCm, inInclusiveRange(minW, maxW), reason: item.name);
          expect(
            item.heightCm,
            inInclusiveRange(minH, maxH),
            reason: item.name,
          );
        }
      }

      final controller = EditorController();
      addTearDown(controller.dispose);
      final first = items.first;
      final second = items.last;
      controller.toggle(first);
      controller.toggle(second);
      controller.setQuantity(second, 3);
      final sum = first.unitPrice! + second.unitPrice! * 3;
      expect(knownTotal(controller.placements), sum);

      final design = SavedDesign(
        id: '1',
        name: entry.key,
        event: entry.key,
        placements: controller.placements,
        layerOrder: controller.layerOrder,
      );
      final restored = SavedDesign.fromJson(design.toJson());
      expect(restored.placements, design.placements);
      expect(knownTotal(restored.placements), sum);
      expect(restored.placements.keys.first.widthCm, first.widthCm);
      expect(restored.placements.keys.last.heightCm, second.heightCm);

      controller.removeSelected();
      expect(controller.quantityOf(second), 2);
      expect(
        knownTotal(controller.placements),
        first.unitPrice! + second.unitPrice! * 2,
      );
    }
    expect(ids, hasLength(180));

    final companyItem = DecorItem.catalog(
      CatalogProduct(
        id: 'firma-urun',
        name: 'Firma ürünü',
        event: 'Kına',
        category: 'LED',
        png: Uint8List(0),
        aspectRatio: 1,
        price: 112575,
        width: 40,
        height: 50,
        stock: 2,
      ),
    );
    expect(companyItem.hasEstimatedPrice, isFalse);
    expect(companyItem.hasEstimatedDimensions, isFalse);
    expect(companyItem.widthCm, 40);
    expect(companyItem.heightCm, 50);
    expect(
      knownTotal({
        companyItem: const DecorPlacement(x: .5, y: .5, quantity: 2),
      }),
      225150,
    );
  });

  testWidgets('07 alan uyarısı varsayılan ürün ölçülerini kullanır', (
    tester,
  ) async {
    final curtain = DecorItem.kinaProducts.first;
    await tester.pumpWidget(
      MaterialApp(
        home: DesignSuggestionsPage(
          placements: {curtain: const DecorPlacement(x: .5, y: .5)},
          roomWidth: 180,
          roomHeight: 190,
        ),
      ),
    );
    expect(find.textContaining('Yaklaşık toplam genişlik'), findsOneWidget);
    expect(find.textContaining('Yaklaşık dekor yüksekliği'), findsOneWidget);
    expect(find.textContaining('kaydı eksik'), findsNothing);
  });
}
