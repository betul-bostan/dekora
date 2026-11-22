import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/dekora_app.dart';
import 'decor_item.dart';
import 'editor_controller.dart';

class RoomPreview extends StatelessWidget {
  const RoomPreview({
    required this.controller,
    this.exportMode = false,
    super.key,
  });

  final EditorController controller;
  final bool exportMode;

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
            return Stack(
              key: const Key('designStack'),
              fit: StackFit.expand,
              children: [
                if (!exportMode) const _RoomLayer(key: Key('layer-room')),
                for (final item in controller.layerOrder)
                  if (controller.placementOf(item) case final placement?)
                    _PositionedDecor(
                      key: Key('layer-${item.name}'),
                      item: item,
                      placement: placement,
                      canvasSize: canvasSize,
                      isSelected:
                          !exportMode && controller.selectedItem == item,
                      controller: controller,
                      interactive: !exportMode,
                    ),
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
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PositionedDecor extends StatelessWidget {
  const _PositionedDecor({
    required this.item,
    required this.placement,
    required this.canvasSize,
    required this.isSelected,
    required this.controller,
    required this.interactive,
    super.key,
  });

  final DecorItem item;
  final DecorPlacement placement;
  final Size canvasSize;
  final bool isSelected;
  final EditorController controller;
  final bool interactive;

  Size get _size {
    final base = switch (item) {
      DecorItem.curtain => Size(
        math.min(canvasSize.width * 0.78, canvasSize.height * 0.55 * 1.6),
        0,
      ),
      DecorItem.led => Size(
        math.min(canvasSize.width * 0.46, canvasSize.height * 0.16 * 4),
        0,
      ),
      DecorItem.throne => Size(
        math.min(canvasSize.height * 0.32 * 0.8, canvasSize.width * 0.3),
        0,
      ),
      DecorItem.goldenPanel => Size(
        math.min(
          canvasSize.height * 0.42 * item.imageAspectRatio!,
          canvasSize.width * 0.25,
        ),
        0,
      ),
    };
    final aspect = switch (item) {
      DecorItem.curtain => 1.6,
      DecorItem.led => 4.0,
      DecorItem.throne => 0.8,
      DecorItem.goldenPanel => item.imageAspectRatio!,
    };
    return Size(
      base.width * placement.scale,
      base.width / aspect * placement.scale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = _size;
    return Positioned(
      left: placement.x * canvasSize.width - size.width / 2,
      top: placement.y * canvasSize.height - size.height / 2,
      width: size.width,
      height: size.height,
      child: GestureDetector(
        key: Key('decor-${item.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: interactive ? () => controller.select(item) : null,
        onPanStart: interactive
            ? (_) => controller.beginInteraction(item)
            : null,
        onPanUpdate: interactive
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
        onPanEnd: interactive ? (_) => controller.endInteraction() : null,
        onPanCancel: interactive ? controller.endInteraction : null,
        child: DecoratedBox(
          key: Key('selection-${item.name}'),
          decoration: BoxDecoration(
            border: isSelected
                ? Border.all(color: DekoraApp.gold, width: 2.5)
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: EdgeInsets.all(isSelected ? 3 : 0),
            child: _DecorArt(item: item),
          ),
        ),
      ),
    );
  }
}

class _DecorArt extends StatelessWidget {
  const _DecorArt({required this.item});

  final DecorItem item;

  @override
  Widget build(BuildContext context) {
    return switch (item) {
      DecorItem.curtain => CustomPaint(painter: _CurtainPainter()),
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
        key: const Key('goldenPanelImage'),
        fit: BoxFit.contain,
        semanticLabel: 'Altın kabartmalı pano, şeffaf fotoğraf kesiti',
      ),
    };
  }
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

class _CurtainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF74243A).withValues(alpha: 0.9);
    final center = size.width / 2;
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.52,
        center,
        size.height * 0.86,
      )
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.52, size.width, 0)
      ..lineTo(size.width, 0)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.7,
        center,
        size.height,
      )
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.7, 0, 0)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      Offset(center, size.height * 0.9),
      4,
      Paint()..color = DekoraApp.gold,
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
