import 'dart:convert';
import 'dart:io';

import 'package:dekora/app/delivery_store.dart';
import 'package:dekora/editor/catalog_product.dart';
import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_review_pages.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final image = File('assets/decor/03_altin_pano_first.png').readAsBytesSync();
  CatalogProduct product(String id) => CatalogProduct(
    id: id,
    name: 'Kesit',
    event: eventNames.first,
    category: 'Taht',
    png: image,
    aspectRatio: .64,
    price: 110050,
    stock: 5,
    width: 100,
    height: 90,
  );

  test('paket tekrar içe aktarılırsa ürün ve talep çoğalmaz', () async {
    final root = await Directory.systemTemp.createTemp('dekora-delivery-');
    addTearDown(() => root.delete(recursive: true));
    final store = DeliveryStore(directory: () async => root);
    final item = DecorItem.catalog(product('p1710078000010'));
    final controller = EditorController()..toggle(item);
    addTearDown(controller.dispose);
    controller.personalize(item, tint: 0xffae4062, opacity: .66);
    controller.setQuantity(item, 3);
    final design = SavedDesign(
      id: '1710078000010',
      name: 'Test',
      placements: controller.placements,
      layerOrder: controller.layerOrder,
      event: eventNames.first,
    );
    String? payload;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(DeliveryStore.transfers, (call) async {
      if (call.method == 'share') {
        payload = call.arguments['payload'] as String;
        return null;
      }
      return payload;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(DeliveryStore.transfers, null),
    );

    await store.share('catalog', [item.product!.toJson()]);
    expect(jsonDecode(payload!)['kind'], 'catalog');
    await store.import('catalog');
    await store.import('catalog');
    expect((await store.products()).single.png, orderedEquals(image));

    await store.share('request', [design.toJson()]);
    await store.import('request');
    expect((await store.importedRequests()).single.colorApprovalStatus, isNull);
    expect((await store.importedRequests()).single.status, isNull);
    await store.share('request', [
      {
        ...design.toJson(),
        'status': 'İnceleniyor',
        'colorApprovalStatus': 'Firma onayladı',
      },
    ]);
    await store.import('request');
    await store.import('request');
    final request = (await store.importedRequests()).single;
    expect(request.status, 'İnceleniyor');
    expect(request.colorApprovalStatus, 'Firma onayladı');
    final imported = (await store.requests()).single;
    expect(imported.layerOrder, controller.layerOrder);
    expect(imported.placements[item]!.tint, 0xffae4062);
    expect(imported.placements[item]!.opacity, .66);
    expect(knownTotal(imported.placements), 330150);
    expect(imported.placements, design.placements);
    expect(imported.placements, hasLength(3));
    for (final placed in imported.placements.keys) {
      expect(placed.product!.png, orderedEquals(image));
    }
    final items = (design.toJson()['items'] as List).cast<Map>();
    expect(items.where((entry) => entry.containsKey('product')), hasLength(1));
    payload = null;
    expect(await store.import('request'), isNull);
    expect((await store.requests()).single.id, design.id);
  });

  test('renk ve öneri yalnız seçilen değişikliği uygular ve geri alınır', () {
    final controller = EditorController()
      ..toggle(DecorItem.curtain)
      ..toggle(DecorItem.throne);
    addTearDown(controller.dispose);
    controller.personalize(DecorItem.throne, tint: 0xffae4062, opacity: .6);
    expect(controller.placementOf(DecorItem.curtain)!.tint, isNull);
    expect(controller.placementOf(DecorItem.throne)!.opacity, .6);
    controller.applyProposal({
      DecorItem.curtain: controller.placementOf(DecorItem.curtain)!,
    });
    expect(controller.placementOf(DecorItem.throne), isNull);
    controller.undo();
    expect(controller.placementOf(DecorItem.throne)!.tint, 0xffae4062);
    controller.undo();
    expect(controller.placementOf(DecorItem.throne)!.tint, isNull);
  });
}
