import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog_product.dart';
import 'decor_item.dart';
import 'organizer_color_mask.dart';

String? decorColorMask(DecorItem item) {
  final asset = item.assetPath;
  if (asset == null || !asset.contains('_products/')) return null;
  final name = asset.substring('assets/editor/'.length).replaceAll('/', '-');
  return 'assets/editor/color_masks/$name';
}

bool supportsDecorColor(DecorItem item) =>
    item.sampleCurtain != null ||
    item.cutoutPng != null ||
    decorColorMask(item) != null;

class RegionalDecorColor extends StatefulWidget {
  const RegionalDecorColor({
    this.organizer,
    this.asset,
    this.mask,
    this.cutout,
    this.fill = false,
    required this.target,
    required this.emissive,
    required this.original,
    super.key,
  }) : assert(
         organizer != null || cutout != null || (asset != null && mask != null),
       );

  final DecorItem? organizer;
  final String? asset;
  final String? mask;
  final Uint8List? cutout;
  final bool fill;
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
    if (widget.organizer case final item?) {
      final region = await OrganizerColorMask.load(item);
      if (!mounted || region == null) return false;
      if (!await _decode(item.product!.png, width: region.width)) return false;
      final mask = await region.decode();
      if (!mounted) {
        mask.dispose();
        return false;
      }
      _decoded.add(mask);
    } else if (widget.cutout case final png?) {
      // SAM alfa kanalı seçili bölgedir. Aynı kaynak ve maske kullanılır,
      // böylece fotoğrafın diğer nesneleri ve şeffaf bölgeler boyanmaz.
      if (!await _decode(png)) return false;
      _decoded.add(_decoded.single.clone());
    } else {
      for (final path in [widget.asset!, widget.mask!]) {
        final bytes = await rootBundle.load(path);
        if (!await _decode(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        )) {
          return false;
        }
      }
    }
    _creamLevels = await _measureCreamLevels();
    if (!mounted) return false;
    _shader = program.fragmentShader();
    return true;
  }

  Future<bool> _decode(Uint8List bytes, {int? width}) async {
    if (!mounted) return false;
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: width,
      allowUpscaling: false,
    );
    try {
      final image = (await codec.getNextFrame()).image;
      if (!mounted) {
        image.dispose();
        return false;
      }
      _decoded.add(image);
      return true;
    } finally {
      codec.dispose();
    }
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
          widget.fill,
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
    this.fill,
  );

  final ui.FragmentShader shader;
  final ui.Image original;
  final ui.Image mask;
  final Color targetColor;
  final bool emissive;
  final (double, double, double) creamLevels;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final source = Size(original.width.toDouble(), original.height.toDouble());
    final targetSize = fill
        ? size
        : applyBoxFit(BoxFit.contain, source, size).destination;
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
        fill || targetColor == const Color(creamFabricTone)
            ? creamLevels.$2
            : -1,
      )
      ..setFloat(8, creamLevels.$3)
      ..setFloat(9, fill ? 1.0 : 0.0)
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
      oldDelegate.emissive != emissive ||
      oldDelegate.fill != fill;
}
