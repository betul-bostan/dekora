import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../editor/catalog_product.dart';
import 'bottom_menu_icons.dart';

const _cream = Color(0xFFF9F3EA);
const _burgundy = Color(0xFF72091F);
const _gold = Color(0xFFBF934F);
const _referenceWidth = 898.0;

class EventSelectionPage extends StatelessWidget {
  const EventSelectionPage({
    required this.onEventSelected,
    required this.onExplore,
    required this.onSaved,
    required this.onProfile,
    super.key,
  });

  final ValueChanged<String> onEventSelected;
  final VoidCallback onExplore;
  final VoidCallback onSaved;
  final VoidCallback onProfile;

  static const _photos = [
    'kina',
    'soz_nisan',
    'dugun',
    'bride',
    'dogum_gunu',
    'cinsiyet_partisi',
  ];
  static const _rowTops = [424.0, 789.0, 1152.0];
  static const _photoHeights = [271.0, 268.0, 267.0];

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: _cream,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.clamp(0.0, 560.0);
            final scale = width / _referenceWidth;
            final cardOffset = scale > 0 ? 10 / scale : 0.0;
            final contentHeight = 1541 + cardOffset;
            final extraInset =
                (MediaQuery.viewPaddingOf(context).top - 57 * scale).clamp(
                  0.0,
                  double.infinity,
                );
            // Kartlar fotoğrafların oranını koruyarak 02'nin ortak ölçeğinde çizilir.
            return SingleChildScrollView(
              padding: EdgeInsets.only(top: extraInset),
              child: Center(
                child: SizedBox(
                  width: width,
                  height: contentHeight * scale,
                  child: FittedBox(
                    child: SizedBox(
                      width: _referenceWidth,
                      height: contentHeight,
                      child: Stack(
                        children: [
                          const Positioned(
                            left: 397,
                            top: 30,
                            width: 106,
                            height: 57,
                            child: CustomPaint(
                              painter: _GoldAccentPainter.leaf(),
                            ),
                          ),
                          const Positioned(
                            top: 89,
                            left: 234,
                            right: 227,
                            height: 58,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 75,
                                  child: Divider(color: _gold, thickness: 1.8),
                                ),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'DEKORA',
                                      style: TextStyle(
                                        fontFamily: 'serif',
                                        color: _burgundy,
                                        fontSize: 51,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 7,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 75,
                                  child: Divider(color: _gold, thickness: 1.8),
                                ),
                              ],
                            ),
                          ),
                          const Positioned(
                            left: 60,
                            right: 60,
                            top: 199,
                            height: 84,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Etkinliğini Seç',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  color: _burgundy,
                                  fontSize: 69,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const Positioned(
                            left: 342,
                            top: 296,
                            width: 220,
                            height: 24,
                            child: CustomPaint(
                              painter: _GoldAccentPainter.underline(),
                            ),
                          ),
                          const Positioned(
                            left: 44,
                            right: 44,
                            top: 330,
                            height: 45,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Hayalindeki etkinlik için ilham veren dekorasyonları keşfet.',
                                style: TextStyle(
                                  color: Color(0xFF3D3B39),
                                  fontSize: 29,
                                ),
                              ),
                            ),
                          ),
                          for (final (index, event) in eventNames.indexed)
                            Positioned(
                              left: index.isEven ? 27 : 460,
                              top: _rowTops[index ~/ 2] + cardOffset,
                              width: 412,
                              height: index < 2 ? 345 : 343,
                              child: _EventCard(
                                title: event,
                                picture: _photos[index],
                                photoHeight: _photoHeights[index ~/ 2],
                                onPressed: () => onEventSelected(event),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.clamp(0.0, 560.0);
            return SizedBox(
              height: 121 * width / _referenceWidth,
              child: Center(
                child: SizedBox(
                  width: width,
                  child: FittedBox(
                    child: SizedBox(
                      width: _referenceWidth,
                      height: 121,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          border: Border.symmetric(
                            horizontal: BorderSide(color: Color(0xFFEDE4D7)),
                          ),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: Row(
                            children: [
                              _EventMenuItem(
                                label: 'Keşfet',
                                icon: BottomMenuIcons.explore,
                                selected: true,
                                onPressed: onExplore,
                              ),
                              _EventMenuItem(
                                label: 'Tasarımlarım',
                                icon: BottomMenuIcons.designs,
                                onPressed: onSaved,
                              ),
                              _EventMenuItem(
                                label: 'Profil',
                                icon: BottomMenuIcons.profile,
                                onPressed: onProfile,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.title,
    required this.picture,
    required this.photoHeight,
    required this.onPressed,
  });

  final String title;
  final String picture;
  final double photoHeight;
  final VoidCallback onPressed;
  static const _corners = BorderRadius.all(Radius.circular(26));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: _corners,
      boxShadow: [
        BoxShadow(
          color: Color(0x20827056),
          offset: Offset(0, 5),
          blurRadius: 10,
        ),
      ],
    ),
    child: Material(
      color: _cream,
      shape: const RoundedRectangleBorder(
        borderRadius: _corners,
        side: BorderSide(color: _gold, width: 1.3),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: photoHeight,
                  child: Image.asset(
                    'assets/event_selection/$picture.png',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 34, right: 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontFamily: 'serif',
                                  color: _burgundy,
                                  fontSize: 35,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 42,
                          color: _burgundy,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: title,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onPressed, borderRadius: _corners),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EventMenuItem extends StatelessWidget {
  const _EventMenuItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _burgundy : const Color(0xFF464644);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onPressed,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Icon(icon, size: 52, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w700,
                  fontSize: 25,
                  color: color,
                ),
              ),
              const Spacer(),
              if (selected)
                const SizedBox(
                  width: 104,
                  height: 4,
                  child: ColoredBox(color: _burgundy),
                ),
              const SizedBox(height: 11),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldAccentPainter extends CustomPainter {
  const _GoldAccentPainter.leaf() : _leaf = true;
  const _GoldAccentPainter.underline() : _leaf = false;

  final bool _leaf;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = _gold
      ..strokeWidth = _leaf ? 3.1 : 4.1
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    if (!_leaf) {
      canvas.drawPath(
        Path()
          ..moveTo(3, 20)
          ..cubicTo(49, 7, 88, 5, 125, 11)
          ..cubicTo(157, 15, 183, 15, 217, 4),
        stroke,
      );
      return;
    }

    canvas.drawPath(
      Path()
        ..moveTo(5, 48)
        ..cubicTo(22, 46, 37, 39, 53, 29)
        ..cubicTo(71, 20, 82, 19, 104, 14)
        ..moveTo(5, 48)
        ..cubicTo(9, 37, 18, 28, 20, 33)
        ..cubicTo(20, 40, 13, 44, 5, 48)
        ..moveTo(38, 36)
        ..cubicTo(38, 21, 46, 9, 59, 3)
        ..cubicTo(58, 16, 50, 29, 38, 36)
        ..moveTo(56, 28)
        ..cubicTo(66, 14, 84, 11, 104, 14)
        ..cubicTo(90, 29, 72, 35, 56, 28)
        ..moveTo(40, 38)
        ..cubicTo(54, 34, 67, 42, 80, 51)
        ..cubicTo(67, 57, 52, 50, 40, 38),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldAccentPainter oldDelegate) =>
      _leaf != oldDelegate._leaf;
}
