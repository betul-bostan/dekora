import 'package:flutter/material.dart';

import '../room_analysis/room_analysis_client.dart';

Widget? roomOverlapWarning(
  RoomAnalysis analysis,
  Rect photo,
  Iterable<Rect> decorations,
) {
  if (photo.isEmpty || analysis.size.isEmpty) return null;
  final scale = photo.width / analysis.size.width;
  RoomDetection? obstacle;
  var largest = 0.0;
  for (final detection in analysis.detections) {
    // YOLO'nun EXIF sonrası kutusu, fotoğrafın ekrandaki konumuna taşınır.
    final box = detection.bounds
        .scaleFromOrigin(scale)
        .shift(photo.topLeft)
        .intersect(photo);
    if (box.isEmpty) continue;
    for (final decor in decorations) {
      final hit = decor.intersect(box);
      if (hit.isEmpty) continue;
      final area = hit.width * hit.height;
      final decorArea = decor.width * decor.height;
      if (area > largest &&
          area >= decorArea * .05 &&
          (area >= decorArea * .15 || area >= box.width * box.height * .40)) {
        obstacle = detection;
        largest = area;
      }
    }
  }
  final warning = switch (obstacle?.label) {
    null => null,
    'Koltuk' => 'Bu konum fotoğraftaki koltukla örtüşüyor.',
    'Sandalye' => 'Bu konum fotoğraftaki sandalyeyle örtüşüyor.',
    'Masa' => 'Bu konum fotoğraftaki masayla örtüşüyor.',
    _ => 'Bu konum fotoğraftaki bir eşyayla örtüşüyor.',
  };
  if (warning == null) return null;
  return Positioned(
    top: 8,
    left: 8,
    right: 8,
    child: IgnorePointer(
      child: Center(
        child: Material(
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(warning, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );
}

extension on Rect {
  Rect scaleFromOrigin(double scale) =>
      Rect.fromLTRB(left * scale, top * scale, right * scale, bottom * scale);
}
