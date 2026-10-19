import 'package:flutter/material.dart';

import '../app/dekora_app.dart';
import 'decor_item.dart';

class RoomPreview extends StatelessWidget {
  const RoomPreview({required this.selectedItems, super.key});

  final Set<DecorItem> selectedItems;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: DekoraApp.gold.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          key: const Key('designStack'),
          fit: StackFit.expand,
          children: [
            const _RoomLayer(key: Key('layer-room')),
            if (selectedItems.contains(DecorItem.curtain))
              const _CurtainLayer(key: Key('layer-curtain')),
            if (selectedItems.contains(DecorItem.led))
              const _LedLayer(key: Key('layer-led')),
            if (selectedItems.contains(DecorItem.throne))
              const _ThroneLayer(key: Key('layer-throne')),
            if (selectedItems.isEmpty)
              const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Katalogdan dekor seçerek başla',
                    style: TextStyle(color: Color(0xFF756B63), fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoomLayer extends StatelessWidget {
  const _RoomLayer({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _RoomPainter());
}

class _CurtainLayer extends StatelessWidget {
  const _CurtainLayer({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _CurtainPainter());
}

class _LedLayer extends StatelessWidget {
  const _LedLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4C7).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99FFD96A),
              blurRadius: 16,
              spreadRadius: 3,
            ),
          ],
        ),
        child: const Text(
          'Mutluluğa Evet',
          style: TextStyle(
            color: Color(0xFF9B6B10),
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class _ThroneLayer extends StatelessWidget {
  const _ThroneLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, 0.84),
      child: FractionallySizedBox(
        widthFactor: 0.34,
        heightFactor: 0.38,
        child: CustomPaint(painter: _ThronePainter()),
      ),
    );
  }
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
      ..moveTo(size.width * 0.08, 0)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.34,
        center,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.34,
        size.width * 0.92,
        0,
      )
      ..lineTo(size.width, 0)
      ..quadraticBezierTo(
        size.width * 0.79,
        size.height * 0.48,
        center,
        size.height * 0.64,
      )
      ..quadraticBezierTo(size.width * 0.21, size.height * 0.48, 0, 0)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      Offset(center, size.height * 0.58),
      5,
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
