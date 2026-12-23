import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog_product.dart';
import 'decor_item.dart';

String? decorColorMask(DecorItem item) {
  final asset = item.assetPath;
  if (asset == null || !asset.contains('_products/')) return null;
  final name = asset.substring('assets/editor/'.length).replaceAll('/', '-');
  return 'assets/editor/color_masks/$name';
}

bool supportsDecorColor(DecorItem item) =>
    item.sampleCurtain != null || decorColorMask(item) != null;

class RegionalDecorColor extends StatefulWidget {
  const RegionalDecorColor({
    required this.asset,
    required this.mask,
    required this.target,
    required this.emissive,
    required this.original,
    super.key,
  });

  final String asset;
  final String mask;
  final Color target;
  final bool emissive;
  final Widget original;

  @override
  State<RegionalDecorColor> createState() => _RegionalDecorColorState();
}

class _RegionalDecorColorState extends State<RegionalDecorColor> {
  static final _program = ui.FragmentProgram.fromAsset(
    'shaders/decor_recolor.frag',
  );
  late final _ready = _load();
  ui.FragmentShader? _shader;
  late (double, double, double) _creamLevels;

  Future<(double, double, double)> _measureCreamLevels() async {
    final original = _decoded[0];
    final mask = _decoded[1];
    final pixels = await original.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (!mounted || pixels == null) return (.25, .55, .85);
    final selection = await mask.toByteData();
    if (!mounted || selection == null) return (.25, .55, .85);
    final histogram = List<int>.filled(256, 0);
    var count = 0;
    for (var i = 0; i < pixels.lengthInBytes; i += 8) {
      if (pixels.getUint8(i + 3) < 160 || selection.getUint8(i + 3) < 190) {
        continue;
      }
      final y =
          (.2126 * pixels.getUint8(i) +
                  .7152 * pixels.getUint8(i + 1) +
                  .0722 * pixels.getUint8(i + 2))
              .round();
      histogram[y]++;
      count++;
    }
    if (count == 0) return (.25, .55, .85);
    double percentile(double fraction) {
      final rank = (count * fraction).ceil();
      var cumulative = 0;
      for (var i = 0; i < histogram.length; i++) {
        cumulative += histogram[i];
        if (cumulative >= rank) return i / 255;
      }
      return 1;
    }

    return (percentile(.10), percentile(.50), percentile(.90));
  }

  final _decoded = <ui.Image>[];

  Future<bool> _load() async {
    final program = await _program;
    if (!mounted) return false;
    for (final path in [widget.asset, widget.mask]) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final ui.Image image;
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
      if (!mounted) {
        image.dispose();
        return false;
      }
      _decoded.add(image);
    }
    _creamLevels = await _measureCreamLevels();
    if (!mounted) return false;
    _shader = program.fragmentShader();
    return true;
  }

  @override
  void dispose() {
    _shader?.dispose();
    for (final image in _decoded) {
      image.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.data != true) return widget.original;
      return CustomPaint(
        painter: _RegionPainter(
          _shader!,
          _decoded[0],
          _decoded[1],
          widget.target,
          widget.emissive,
          _creamLevels,
        ),
        child: const SizedBox.expand(),
      );
    },
  );
}

class _RegionPainter extends CustomPainter {
  const _RegionPainter(
    this.shader,
    this.original,
    this.mask,
    this.targetColor,
    this.emissive,
    this.creamLevels,
  );

  final ui.FragmentShader shader;
  final ui.Image original;
  final ui.Image mask;
  final Color targetColor;
  final bool emissive;
  final (double, double, double) creamLevels;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final source = Size(original.width.toDouble(), original.height.toDouble());
    final targetSize = applyBoxFit(BoxFit.contain, source, size).destination;
    final target = Alignment.center.inscribe(targetSize, Offset.zero & size);
    // Kaynak ve bölge maskesi aynı koordinatlarda örneklenir.
    // Shader, sınır dışındaki pikselleri ve kaynak alfa değerini korur.
    shader
      ..setFloat(0, target.width)
      ..setFloat(1, target.height)
      ..setFloat(2, targetColor.r)
      ..setFloat(3, targetColor.g)
      ..setFloat(4, targetColor.b)
      ..setFloat(5, emissive ? 1 : 0)
      ..setFloat(6, creamLevels.$1)
      ..setFloat(
        7,
        targetColor == const Color(creamFabricTone) ? creamLevels.$2 : -1,
      )
      ..setFloat(8, creamLevels.$3)
      ..setImageSampler(0, original)
      ..setImageSampler(1, mask);
    canvas.save();
    canvas.translate(target.left, target.top);
    canvas.drawRect(Offset.zero & targetSize, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RegionPainter oldDelegate) =>
      oldDelegate.shader != shader ||
      oldDelegate.targetColor != targetColor ||
      oldDelegate.emissive != emissive;
}
