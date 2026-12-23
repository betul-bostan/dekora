import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  );

  final ui.FragmentShader shader;
  final ui.Image original;
  final ui.Image mask;
  final Color targetColor;
  final bool emissive;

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
