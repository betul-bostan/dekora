import 'dart:convert';

import 'package:dekora/editor/decor_item.dart';
import 'package:dekora/editor/editor_controller.dart';
import 'package:dekora/editor/room_preview.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 160 × 100, yalnız alttaki 40 satır zemin.
  final floor = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAKAAAABkCAAAAAAk3WRTAAAAQklEQVR42u3OMREAMAgEsKf+PYMKegyJgiQAAAAAAAAAAAD8Vn08+CIoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKLhiADywAU8KXrhDAAAAAElFTkSuQmCC',
  );
  RoomAnalysis analysis(String id, List<RoomDetection> boxes) => RoomAnalysis(
    analysisId: id,
    size: const Size(160, 100),
    photo: floor,
    wallMask: null,
    floorMask: floor,
    detections: boxes,
  );

  testWidgets('taht uyarısı taşıma, boyut ve yeni analizle güncellenir', (
    tester,
  ) async {
    final first = analysis('R01', [
      const RoomDetection('Koltuk', Rect.fromLTRB(57.2, 50, 100, 96)),
    ]);
    final second = analysis('R02', [
      const RoomDetection('Masa', Rect.fromLTRB(61, 50, 100, 96)),
    ]);
    final controller = EditorController()..toggle(DecorItem.throne);
    addTearDown(controller.dispose);
    Future<void> show(RoomAnalysis source) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 320,
            child: RoomPreview(
              controller: controller,
              roomPhoto: source.photo,
              roomAnalysis: source,
            ),
          ),
        ),
      ),
    );
    const decor = Key('decor-throne');
    final couch = find.textContaining('fotoğraftaki koltukla örtüşüyor');
    final table = find.textContaining('fotoğraftaki masayla örtüşüyor');
    await show(first);
    final photo = tester.getRect(find.byKey(const Key('layer-room-photo')));
    final drawn = tester.getRect(find.byKey(decor));
    expect(photo.size, const Size(400, 250));
    expect(drawn.width, 64);
    expect(drawn.center.dy, photo.top + .77 * photo.height);
    expect(couch, findsOneWidget);

    await tester.drag(find.byKey(decor), const Offset(-140, 0));
    await show(first);
    expect(couch, findsNothing);
    controller.moveTo(DecorItem.throne, x: .30, y: .77);
    await show(first);
    expect(couch, findsNothing);
    controller.scaleTo(DecorItem.throne, 1.4);
    await show(first);
    expect(couch, findsOneWidget);

    controller.moveTo(DecorItem.throne, x: .50, y: .77);
    await show(second);
    expect(couch, findsNothing);
    expect(table, findsOneWidget);
    expect(
      tester.widget<RoomPreview>(find.byType(RoomPreview)).roomAnalysis,
      same(second),
    );
    await show(
      RoomAnalysis(
        analysisId: 'maskesiz',
        size: second.size,
        photo: second.photo,
        wallMask: null,
        floorMask: null,
        detections: const [],
      ),
    );
    await tester.pumpAndSettle();
    expect(table, findsNothing);
    expect(find.text('Önerilen alan'), findsNothing);
  });
}
