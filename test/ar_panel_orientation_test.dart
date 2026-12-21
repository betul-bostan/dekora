import 'dart:math' as math;

import 'package:dekora/ar_experiment/evimde_gor_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

void main() {
  test('kamera panonun önündeyken ön yüz dönüşü korunur', () {
    final cameraPose = vector.Matrix4.identity()
      ..setTranslation(vector.Vector3(0, 1, 2));

    final rotation = panelRotationFacingCamera(
      anchorTransform: vector.Matrix4.identity(),
      cameraPose: cameraPose,
    );

    expect(rotation.xyz, vector.Vector3(0, 1, 0));
    expect(rotation.w, 0);
  });

  test('kamera panonun arkasındayken pano bir kez öne çevrilir', () {
    final cameraPose = vector.Matrix4.identity()
      ..setTranslation(vector.Vector3(0, 1, -2));

    final rotation = panelRotationFacingCamera(
      anchorTransform: vector.Matrix4.identity(),
      cameraPose: cameraPose,
    );

    expect(rotation.xyz, vector.Vector3(0, 1, 0));
    expect(rotation.w, closeTo(math.pi, 0.000001));
  });

  test('kamera pozu yoksa pano anchor yönünde sabit kalır', () {
    final rotation = panelRotationFacingCamera(
      anchorTransform: vector.Matrix4.identity(),
      cameraPose: null,
    );

    expect(rotation.w, 0);
  });

  test('ilk kamera yönü döndürülmüş anchor uzayında hesaplanır', () {
    final anchor = vector.Matrix4.rotationY(math.pi / 2)
      ..setTranslation(vector.Vector3(4, 0, 1));
    final camera = vector.Matrix4.identity()
      ..setTranslation(anchor.transformed3(vector.Vector3(2, 1, 2)));

    final rotation = panelRotationFacingCamera(
      anchorTransform: anchor,
      cameraPose: camera,
    );

    expect(rotation.w, closeTo(math.pi / 4, 0.000001));
  });
}
