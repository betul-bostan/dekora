import 'dart:convert';

import 'package:dekora/room_analysis/guided_cutout_dialog.dart';
import 'package:dekora/room_analysis/room_analysis_client.dart';
import 'package:dekora/room_analysis/room_analysis_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Müşteri parça ekleme penceresinde iki bölge çizebilir', (
    tester,
  ) async {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a7aQAAAAASUVORK5CYII=';
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: RoomAnalysisPage(
          analysis: RoomAnalysis(
            analysisId: '0123456789abcdef0123456789abcdef',
            size: const Size(1448, 1086),
            photo: base64Decode(png),
            wallMask: null,
            floorMask: null,
            detections: const [],
          ),
          serviceBase: Uri.parse('http://127.0.0.1:8767'),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Sonucu Düzelt'));
    await tester.tap(find.text('Sonucu Düzelt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parça Ekle'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final editor = find.byType(GuidedCutoutDialog);
    final frame = tester.getRect(
      find.descendant(of: editor, matching: find.byType(Image)),
    );
    final submit = find.widgetWithText(TextButton, 'SAM ile Kesiti Bul');
    expect(tester.widget<TextButton>(submit).onPressed, isNull);
    await tester.dragFrom(
      frame.topLeft + const Offset(16, 16),
      const Offset(72, 45),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(
      frame.topLeft + const Offset(100, 65),
      const Offset(64, 48),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(submit).onPressed, isNotNull);
    expect(
      find.descendant(of: editor, matching: find.byType(Positioned)),
      findsNWidgets(2),
    );
  });
}
