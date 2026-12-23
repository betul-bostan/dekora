import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'decor_item.dart';

part 'regional_decor_masks.dart';

String? decorColorMask(DecorItem item) {
  final asset = item.assetPath;
  if (asset == null || !asset.contains('_products/')) return null;
  final name = asset.substring('assets/editor/'.length).replaceAll('/', '-');
  return _unmasked.contains(name) ? null : 'assets/editor/color_masks/$name';
}

bool supportsDecorColor(DecorItem item) =>
    item.sampleCurtain != null || decorColorMask(item) != null;

class RegionalDecorColor extends StatefulWidget {
  const RegionalDecorColor({
    required this.asset,
    required this.mask,
    required this.filter,
    required this.original,
    super.key,
  });

  final String asset;
  final String mask;
  final ColorFilter filter;
  final Widget original;

  @override
  State<RegionalDecorColor> createState() => _RegionalDecorColorState();
}

class _RegionalDecorColorState extends State<RegionalDecorColor> {
  late final _images = _load();
  final _decoded = <ui.Image>[];

  Future<List<ui.Image>> _load() async {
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
        return const [];
      }
      _decoded.add(image);
    }
    return _decoded;
  }

  @override
  void dispose() {
    for (final image in _decoded) {
      image.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ui.Image>>(
    future: _images,
    builder: (context, snapshot) {
      final images = snapshot.data;
      if (images == null || images.length != 2) return widget.original;
      return CustomPaint(
        painter: _RegionPainter(images[0], images[1], widget.filter),
        child: const SizedBox.expand(),
      );
    },
  );
}

class _RegionPainter extends CustomPainter {
  const _RegionPainter(this.original, this.mask, this.filter);

  final ui.Image original;
  final ui.Image mask;
  final ColorFilter filter;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final source = Size(original.width.toDouble(), original.height.toDouble());
    final targetSize = applyBoxFit(BoxFit.contain, source, size).destination;
    final target = Alignment.center.inscribe(targetSize, Offset.zero & size);
    final src = Offset.zero & source;
    // Maske, renk dönüşümünü üründeki seçili malzemeyle sınırlar.
    // SrcAtop, ürünün kaynak alfa kanalını ve maske dışındaki pikselleri korur.
    canvas.saveLayer(target, Paint());
    canvas.drawImageRect(original, src, target, Paint());
    canvas.saveLayer(target, Paint()..blendMode = BlendMode.srcATop);
    canvas.drawImageRect(original, src, target, Paint()..colorFilter = filter);
    canvas.drawImageRect(
      mask,
      src,
      target,
      Paint()..blendMode = BlendMode.dstIn,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RegionPainter oldDelegate) =>
      oldDelegate.original != original ||
      oldDelegate.mask != mask ||
      oldDelegate.filter != filter;
}
