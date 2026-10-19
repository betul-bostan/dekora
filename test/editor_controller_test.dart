import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bir sürükleme tek geri alma adımıdır', () {
    final controller = EditorController()..toggle(DecorItem.led);
    final initial = controller.placementOf(DecorItem.led)!;

    controller.beginInteraction(DecorItem.led);
    controller.moveTo(DecorItem.led, x: 0.6, y: 0.5);
    controller.moveTo(DecorItem.led, x: 0.7, y: 0.6);
    controller.endInteraction();

    controller.undo();
    expect(controller.placementOf(DecorItem.led), initial);
    controller.undo();
    expect(controller.placementOf(DecorItem.led), isNull);
  });

  test('ekleme kaldırma boyutlandırma ve temizleme geri alınır', () {
    final controller = EditorController();
    controller.toggle(DecorItem.curtain);
    controller.toggle(DecorItem.led);

    controller.beginInteraction(DecorItem.led);
    controller.scaleTo(DecorItem.led, 1.3);
    controller.endInteraction();
    expect(controller.placementOf(DecorItem.led)!.scale, 1.3);
    controller.undo();
    expect(controller.placementOf(DecorItem.led)!.scale, 1);

    controller.removeSelected();
    expect(controller.placementOf(DecorItem.led), isNull);
    controller.undo();
    expect(controller.placementOf(DecorItem.led), isNotNull);

    controller.clear();
    expect(controller.isEmpty, isTrue);
    controller.undo();
    expect(controller.selectedItems, {DecorItem.curtain, DecorItem.led});
  });

  test('normalize konum ve ölçek görünüm boyutundan bağımsız saklanır', () {
    final controller = EditorController()..toggle(DecorItem.throne);
    controller.beginInteraction(DecorItem.throne);
    controller.moveTo(DecorItem.throne, x: 0.25, y: 0.75);
    controller.scaleTo(DecorItem.throne, 1.2);
    controller.endInteraction();

    expect(
      controller.placementOf(DecorItem.throne),
      const DecorPlacement(x: 0.25, y: 0.75, scale: 1.2),
    );
  });
}
