import 'dart:convert';
import 'dart:ui';

import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/design_store.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Adsız SAM kesiti seçilebilir ve tasarımla yeniden açılır', () {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a7aQAAAAASUVORK5CYII=';
    final part = RoomCutout.fromJson({
      'candidateId': '0123456789ab-1122334455667788',
      'bounds': [.2, .3, .6, .7],
      'png': png,
    });
    expect(part.bounds, const Rect.fromLTRB(.2, .3, .6, .7));
    final item = DecorItem.photoCutout(part.id, part.png, 1.3);
    final controller = EditorController()..toggle(item);
    addTearDown(controller.dispose);
    expect(controller.selectedItem, item);
    expect(item.unitPrice, isNull);
    expect(item.catalogCategory, 'Diğer');

    final original = SavedDesign(
      id: '1',
      name: 'Oda kesiti',
      placements: controller.placements,
      layerOrder: controller.layerOrder,
    );
    final reopened = SavedDesign.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );
    expect(reopened.placements, original.placements);
    final decoded = reopened.placements.keys.single;
    expect(decoded.name, item.name);
    expect(decoded.label, 'Seçili kesit');
    expect(decoded.cutoutPng, part.png);
    expect(decoded.imageAspectRatio, 1.3);
  });
}
