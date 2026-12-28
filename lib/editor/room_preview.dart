import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox, BoxHitTestResult;

import '../app/dekora_app.dart';
import '../room_analysis/cutout_alpha.dart';
import '../room_analysis/room_analysis_client.dart';
import 'catalog_product.dart';
import 'decor_item.dart';
import 'editor_controller.dart';
import 'photo_curtain_recolor.dart';
import 'regional_decor_color.dart';
import 'room_placement_guide.dart';

class RoomPreview extends StatelessWidget {
  const RoomPreview({
    required this.controller,
    this.exportMode = false,
    this.isolateDragUpdates = false,
    this.roomPhoto,
    this.roomPhotoLabel,
    this.roomAnalysis,
    this.curtainTint,
    this.curtainSelected = false,
    this.onCurtainTap,
    this.paintOrder,
    super.key,
  });

  final EditorController controller;
  final bool exportMode;
  final bool isolateDragUpdates;
  final Uint8List? roomPhoto;
  final String? roomPhotoLabel;
  final RoomAnalysis? roomAnalysis;
  final int? curtainTint;
  final bool curtainSelected;
  final VoidCallback? onCurtainTap;
  final List<DecorItem>? paintOrder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: exportMode
            ? const BoxDecoration()
            : BoxDecoration(
                border: Border.all(
                  color: DekoraApp.gold.withValues(alpha: 0.55),
                ),
                borderRadius: BorderRadius.circular(22),
              ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final canvasSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final analysis = roomAnalysis;
            final photoRect =
                analysis != null && roomPhoto != null && !analysis.size.isEmpty
                ? Alignment.center.inscribe(
                    applyBoxFit(
                      BoxFit.contain,
                      analysis.size,
                      canvasSize,
                    ).destination,
                    Offset.zero & canvasSize,
                  )
                : null;
            final decorArea = photoRect ?? (Offset.zero & canvasSize);
            final curtain =
                photoRect != null && identical(roomPhoto, analysis?.photo)
                ? analysis?.curtain
                : null;
            final warning =
                !exportMode &&
                    photoRect != null &&
                    identical(roomPhoto, analysis!.photo)
                ? roomOverlapWarning(analysis, photoRect, [
                    for (final entry in controller.placements.entries)
                      if (entry.value.opacity > 0 &&
                          entry.key.photoBounds == null)
                        _decorBounds(entry.key, entry.value, decorArea),
                  ])
                : null;
            final layers = paintOrder ?? controller.layerOrder;
            final photoFirst = [
              ...layers.where((item) => item.photoBounds != null),
              ...layers.where((item) => item.photoBounds == null),
            ];
            return Stack(
              key: const Key('designStack'),
              fit: StackFit.expand,
              children: [
                if (!exportMode)
                  if (roomPhoto case final photo?)
                    Positioned.fromRect(
                      rect: photoRect ?? (Offset.zero & canvasSize),
                      child: Image.memory(
                        photo,
                        key: const Key('layer-room-photo'),
                        fit: BoxFit.contain,
                        cacheWidth: 1080,
                      ),
                    )
                  else
                    const _RoomLayer(key: Key('layer-room')),
                if (!exportMode && curtain != null)
                  Positioned.fromRect(
                    rect: photoRect!,
                    child: LayoutBuilder(
                      builder: (context, limits) {
                        // Hem dokunuş hem kesit, yönü düzeltilmiş fotoğrafın
                        // aynı ölçeği ve aynı ofseti üzerinden dönüştürülür.
                        final scale = limits.maxWidth / analysis!.size.width;
                        final maskRect = Rect.fromLTWH(
                          curtain.bounds.left * scale,
                          curtain.bounds.top * scale,
                          curtain.bounds.width * scale,
                          curtain.bounds.height * scale,
                        );
                        final tint = curtainTint;
                        final lightFabric = tint == catalogColors['Krem']
                            ? const Color(creamFabricTone)
                            : tint == catalogColors['Pembe']
                            ? const Color(0xfff1b7ca)
                            : null;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            if (tint != null || curtainSelected)
                              Positioned.fromRect(
                                rect: maskRect,
                                child: IgnorePointer(
                                  child: lightFabric != null
                                      ? Image(
                                          image: PhotoCurtainRecolor(
                                            curtain,
                                            lightFabric,
                                          ),
                                          fit: BoxFit.fill,
                                        )
                                      : tint != null
                                      ? ColorFiltered(
                                          colorFilter: _photoCurtainColor(
                                            curtain,
                                            tint,
                                          ),
                                          child: Image.memory(
                                            curtain.cutout,
                                            fit: BoxFit.fill,
                                          ),
                                        )
                                      : Image.memory(
                                          curtain.cutout,
                                          fit: BoxFit.fill,
                                          color: const Color(0x44D9B75E),
                                          colorBlendMode: BlendMode.srcIn,
                                        ),
                                ),
                              ),
                            if (onCurtainTap case final select?)
                              GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTapUp: (details) {
                                  if (curtain.contains(
                                    details.localPosition / scale,
                                  )) {
                                    select();
                                  }
                                },
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                for (final item in photoFirst)
                  if (controller.placementOf(item) case final placement?
                      when item.sourceAnalysisId == null ||
                          item.sourceAnalysisId == analysis?.analysisId ||
                          exportMode)
                    _PositionedDecor(
                      key: Key('layer-${item.name}'),
                      item: item,
                      bounds: _decorBounds(item, placement, decorArea),
                      placement: placement,
                      canvasSize: decorArea.size,
                      isSelected:
                          !exportMode && controller.selectedItem == item,
                      controller: controller,
                      interactive: !exportMode,
                      sceneOnly: isolateDragUpdates,
                    ),
                ?warning,
                if (!exportMode && controller.isEmpty)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Katalogdan dekor seçerek başla',
                        style: TextStyle(
                          color: Color(0xFF756B63),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                // AR kompozisyonuna arka plan ve önizleme etiketi dahil edilmez.
                if (!exportMode)
                  if (roomPhotoLabel case final label?)
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 8,
                      child: IgnorePointer(
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                label,
                                style: Theme.of(context).textTheme.labelSmall,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Rect _decorBounds(DecorItem item, DecorPlacement placement, Rect area) {
  if (item.photoBounds case final bounds?) {
    return Rect.fromCenter(
      center: Offset(
        area.left + placement.x * area.width,
        area.top + placement.y * area.height,
      ),
      width: bounds.width * area.width * placement.scale,
      height: bounds.height * area.height * placement.scale,
    );
  }
  final (widthFraction, heightFraction, aspect) = switch (item.catalogSource) {
    _ when item.sampleCurtain != null || item.assetCategory == 'Fon Perde' => (
      .78,
      .55,
      item.imageAspectRatio!,
    ),
    DecorItem.led => (.46, .16, 4.0),
    DecorItem.throne => (.30, .32, .8),
    DecorItem.goldenPanel => (.25, .42, item.imageAspectRatio!),
    _ => (.45, .46, item.imageAspectRatio ?? 1),
  };
  final width =
      math.min(
        area.width * widthFraction,
        area.height * heightFraction * aspect,
      ) *
      placement.scale;
  return Rect.fromCenter(
    center: Offset(
      area.left + placement.x * area.width,
      area.top + placement.y * area.height,
    ),
    width: width,
    height: width / aspect,
  );
}

class _PositionedDecor extends StatefulWidget {
  const _PositionedDecor({
    required this.item,
    required this.bounds,
    required this.placement,
    required this.canvasSize,
    required this.isSelected,
    required this.controller,
    required this.interactive,
    required this.sceneOnly,
    super.key,
  });

  final DecorItem item;
  final Rect bounds;
  final DecorPlacement placement;
  final Size canvasSize;
  final bool isSelected;
  final EditorController controller;
  final bool interactive;
  final bool sceneOnly;

  @override
  State<_PositionedDecor> createState() => _PositionedDecorState();
}

class _PositionedDecorState extends State<_PositionedDecor> {
  late Widget _art = _buildArt();

  Widget _buildArt() => RepaintBoundary(
    child: DecorArt(item: widget.item, tint: widget.placement.tint),
  );

  @override
  void didUpdateWidget(covariant _PositionedDecor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.item, widget.item) ||
        oldWidget.placement.tint != widget.placement.tint) {
      _art = _buildArt();
    }
  }

  @override
  Widget build(BuildContext context) {
    final _PositionedDecor(
      :bounds,
      :placement,
      :item,
      :interactive,
      :controller,
      :isSelected,
      :canvasSize,
    ) = widget;
    final size = bounds.size;
    Widget art = _art;
    if (placement.opacity != 1) {
      art = Opacity(opacity: placement.opacity, child: art);
    }
    final draggable = interactive && item.photoBounds == null;
    final layer = Semantics(
      label: interactive ? '${item.label} katmanı' : null,
      child: GestureDetector(
        key: Key('decor-${item.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: interactive ? () => controller.select(item) : null,
        onPanStart: draggable ? (_) => controller.beginInteraction(item) : null,
        onPanUpdate: draggable
            ? (details) {
                final current = controller.placementOf(item);
                if (current == null) return;
                final halfX = math.min(0.5, size.width / canvasSize.width / 2);
                final halfY = math.min(
                  0.5,
                  size.height / canvasSize.height / 2,
                );
                controller.moveTo(
                  item,
                  sceneOnly: widget.sceneOnly,
                  x: (current.x + details.delta.dx / canvasSize.width).clamp(
                    halfX,
                    1 - halfX,
                  ),
                  y: (current.y + details.delta.dy / canvasSize.height).clamp(
                    halfY,
                    1 - halfY,
                  ),
                );
              }
            : null,
        onPanEnd: draggable ? (_) => controller.endInteraction() : null,
        onPanCancel: draggable ? controller.endInteraction : null,
        child: DecoratedBox(
          key: Key('selection-${item.name}'),
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: isSelected
                ? Border.all(color: DekoraApp.gold, width: 2.5)
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              isSelected && item.photoBounds == null ? 3 : 0,
            ),
            child: art,
          ),
        ),
      ),
    );
    final png = item.photoBounds == null ? null : item.cutoutPng;
    return Positioned.fromRect(
      rect: bounds,
      // Dışa aktarırken kesit ağacını koru. PNG yakalanmadan önce
      // renk shader’ının yeniden yüklenmesini önler.
      child: png == null
          ? layer
          : FutureBuilder<CutoutAlpha?>(
              future: CutoutAlpha.load(png),
              builder: (context, snapshot) => _CutoutHitTest(
                mask: snapshot.data,
                child: IgnorePointer(
                  ignoring: interactive && snapshot.data == null,
                  child: layer,
                ),
              ),
            ),
    );
  }
}

class _CutoutHitTest extends SingleChildRenderObjectWidget {
  const _CutoutHitTest({required this.mask, required super.child});

  final CutoutAlpha? mask;

  @override
  _CutoutHitBox createRenderObject(BuildContext context) => _CutoutHitBox(mask);

  @override
  void updateRenderObject(BuildContext context, _CutoutHitBox renderObject) =>
      renderObject.mask = mask;
}

class _CutoutHitBox extends RenderProxyBox {
  _CutoutHitBox(this.mask);
  CutoutAlpha? mask;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !size.isEmpty &&
      (mask?.contains(position.dx / size.width, position.dy / size.height) ??
          false) &&
      super.hitTest(result, position: position);
}

class DecorArt extends StatelessWidget {
  const DecorArt({required this.item, required this.tint, super.key});

  final DecorItem item;
  final int? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint;
    final art = switch (item.catalogSource) {
      _ when item.sampleCurtain != null => Image.asset(
        item.assetPath!,
        fit: BoxFit.contain,
      ),
      DecorItem.led => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4C7).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99FFD96A),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              'Mutluluğa Evet',
              style: TextStyle(
                color: Color(0xFF9B6B10),
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ),
      DecorItem.throne => CustomPaint(painter: _ThronePainter()),
      DecorItem.goldenPanel => Image.asset(
        item.assetPath!,
        key: Key(
          item.instanceId == null
              ? 'goldenPanelImage'
              : 'goldenPanelImage-${item.instanceId}',
        ),
        fit: BoxFit.contain,
        semanticLabel: 'Altın kabartmalı pano, şeffaf fotoğraf kesiti',
      ),
      _ when item.assetPath != null => Image.asset(
        item.assetPath!,
        fit: BoxFit.contain,
      ),
      _ => Image.memory(
        item.cutoutPng ?? item.product!.png,
        fit: item.photoBounds == null ? BoxFit.contain : BoxFit.fill,
      ),
    };
    if (color == null ||
        (color != catalogColors['Krem'] &&
            color == catalogColors[item.sampleCurtain?.colorName])) {
      return art;
    }
    final filter =
        color == catalogColors['Bordo'] &&
            (item.sampleCurtain != null || item.catalogCategory == 'Fon Perde')
        ? burgundyFabricFilter(item)
        : _layerColor(
            Color(color == catalogColors['Krem'] ? creamFabricTone : color),
          );
    if (item.sampleCurtain != null) {
      return ColorFiltered(colorFilter: filter, child: art);
    }
    final mask = decorColorMask(item);
    if (mask == null && item.cutoutPng == null && item.product == null) {
      return art;
    }
    return RegionalDecorColor(
      key: ValueKey(item.assetPath ?? item.cutoutPng ?? item.product?.png),
      organizer: item.product == null ? null : item,
      asset: item.assetPath,
      mask: mask,
      cutout: item.cutoutPng,
      fill: item.photoBounds != null,
      target: switch (color) {
        0xffeee0be => const Color(creamFabricTone),
        0xffffacc9 => const Color(0xffe8aebc),
        0xffae4062 => const Color(0xff711c34),
        _ => Color(color),
      },
      emissive: item.catalogCategory == 'LED',
      original: art,
    );
  }
}

ColorFilter burgundyFabricFilter(DecorItem? item) {
  const tone = Color(burgundyFabricTone);
  // Siyah kesitin kıvrımları çok dar bir parlaklık aralığındadır.
  // Bu aralığı bordo orta tonlarına taşı ve alfa kanalını koru.
  final isBlack = item?.sampleCurtain?.colorName == 'Siyah';
  final gain = isBlack ? 4.08 : .74;
  final offset = isBlack ? .43 : .17;
  List<double> channel(double target) => [
    .2126 * target * gain,
    .7152 * target * gain,
    .0722 * target * gain,
    0,
    255 * target * offset,
  ];
  return ColorFilter.matrix([
    ...channel(tone.r),
    ...channel(tone.g),
    ...channel(tone.b),
    0,
    0,
    0,
    1,
    0,
  ]);
}

ColorFilter _layerColor(Color color) {
  // Kumaşın ve diğer ürün kesitlerinin ışık farklarını hedef renge taşı.
  // Alfa kanalı olduğu gibi kaldığından renk yalnız katmanın içine uygulanır.
  List<double> channel(double target) {
    final contrast = 0.16 + 0.45 * target;
    return [
      0.2126 * contrast,
      0.7152 * contrast,
      0.0722 * contrast,
      0,
      255 * target - 0.45 * 255 * contrast,
    ];
  }

  return ColorFilter.matrix([
    ...channel(color.r),
    ...channel(color.g),
    ...channel(color.b),
    0,
    0,
    0,
    1,
    0,
  ]);
}

ColorFilter _photoCurtainColor(RoomCurtain curtain, int tint) {
  if (tint == catalogColors['Siyah']) return _layerColor(Color(tint));
  final isBurgundy = tint == catalogColors['Bordo'];
  final color = isBurgundy ? const Color(burgundyFabricTone) : Color(tint);
  // YÖNTEM: BİLGİSAYARLI GÖRÜ — Kaynak kumaşın aydınlığını hedef renge
  // ölçekle. Koyu fotoğrafta bile kıvrımlar okunur. Alfa aynen korunur.
  final center = isBurgundy ? .69 : .83;
  final brightest = math.max(color.r, math.max(color.g, color.b));
  final peak = isBurgundy ? .96 : .98 / brightest;
  final highlights = math.max(1, curtain.highlight - curtain.midtone);
  final shadows = math.max(1, curtain.midtone - curtain.shadow);
  final gain = math.min(
    .015,
    math.min(.46 / (highlights + shadows), (peak - center) / highlights),
  );
  List<double> channel(double target) => [
    .2126 * target * gain,
    .7152 * target * gain,
    .0722 * target * gain,
    0,
    255 * target * (center - gain * curtain.midtone),
  ];

  return ColorFilter.matrix([
    ...channel(color.r),
    ...channel(color.g),
    ...channel(color.b),
    0,
    0,
    0,
    1,
    0,
  ]);
}

class _RoomLayer extends StatelessWidget {
  const _RoomLayer({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _RoomPainter());
}

class _RoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF2E9DC),
    );
    final floorTop = size.height * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop, size.width, size.height - floorTop),
      Paint()..color = const Color(0xFFD9C4AA),
    );
    canvas.drawLine(
      Offset(0, floorTop),
      Offset(size.width, floorTop),
      Paint()
        ..color = const Color(0xFFC2A98C)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ThronePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = DekoraApp.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final fill = Paint()..color = const Color(0xFFF8E9CC);
    final back = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.16,
        0,
        size.width * 0.68,
        size.height * 0.75,
      ),
      Radius.circular(size.width * 0.3),
    );
    canvas
      ..drawRRect(back, fill)
      ..drawRRect(back, gold);
    final seat = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.27),
      const Radius.circular(10),
    );
    canvas
      ..drawRRect(seat, fill)
      ..drawRRect(seat, gold)
      ..drawLine(
        Offset(size.width * 0.14, size.height * 0.84),
        Offset(size.width * 0.1, size.height),
        gold,
      )
      ..drawLine(
        Offset(size.width * 0.86, size.height * 0.84),
        Offset(size.width * 0.9, size.height),
        gold,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
