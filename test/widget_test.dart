import 'package:dekora/app/dekora_app.dart';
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
    await tester.tap(find.byKey(Key('catalog-$name')));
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
