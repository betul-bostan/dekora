import 'dart:io';
import 'dart:typed_data';

import 'package:dekora/room_analysis/room_photo_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _Gallery extends ImagePicker {
  XFile? selected;
  XFile? recovered;
  ImageSource? lastSource;

  @override
  Future<LostDataResponse> retrieveLostData() async => recovered == null
      ? LostDataResponse.empty()
      : LostDataResponse(file: recovered);

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    lastSource = source;
    return selected;
  }
}

void main() {
  final photo = XFile.fromData(
    File('assets/decor/03_altin_pano_first.png').readAsBytesSync(),
  );

  Future<void> open(
    WidgetTester tester,
    _Gallery gallery, {
    String serviceUrl = 'http://localhost:8765',
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: RoomPhotoPage(picker: gallery, serviceUrl: serviceUrl),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester) async {
    await tester.tap(find.text('Galeriden Seç'));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester) =>
      tester
          .widget<FilledButton>(
            find.byWidgetPredicate((widget) => widget is FilledButton),
          )
          .onPressed !=
      null;

  testWidgets('geçersiz seçim açıklanır, geçerli seçim iptalde korunur', (
    tester,
  ) async {
    final gallery = _Gallery()..selected = XFile.fromData(Uint8List(8));
    await open(tester, gallery);
    await pick(tester);
    expect(find.text('JPEG veya PNG fotoğraf seç.'), findsOneWidget);
    expect(enabled(tester), isFalse);

    gallery.selected = photo;
    await pick(tester);
    expect(find.byType(Image), findsOneWidget);
    expect(enabled(tester), isTrue);

    gallery.selected = null;
    await pick(tester);
    expect(find.byType(Image), findsOneWidget);
    expect(enabled(tester), isTrue);
  });

  testWidgets('Android galeri sonucu geri alındığında düğme etkinleşir', (
    tester,
  ) async {
    await open(tester, _Gallery()..recovered = photo);
    expect(find.byType(Image), findsOneWidget);
    expect(enabled(tester), isTrue);
  });

  testWidgets('geçersiz adres ekranda açıklanır', (tester) async {
    await open(
      tester,
      _Gallery()..recovered = photo,
      serviceUrl: 'yanlış-adres',
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('adresi eksik veya geçersiz'), findsOneWidget);
    expect(enabled(tester), isFalse);
  });

  testWidgets('kamera fotoğrafı aynı analiz düğmesini etkinleştirir', (
    tester,
  ) async {
    final picker = _Gallery()..selected = photo;
    await open(tester, picker);
    await tester.tap(find.text('Fotoğraf Çek'));
    await tester.pumpAndSettle();
    expect(picker.lastSource, ImageSource.camera);
    expect(enabled(tester), isTrue);
  });
}
