import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({
    required this.onCustomer,
    required this.onOrganizer,
    super.key,
  });

  final VoidCallback onCustomer;
  final VoidCallback onOrganizer;

  static const _cream = Color(0xFFFCF5EB);
  static const _gold = Color(0xFFC48B34);
  static const _art = 'assets/role_selection';
  static const _referenceWidth = 899.0;
  static const _referenceHeight = 1590.0;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: _cream,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: _cream,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.clamp(0.0, 560.0);
            // Görsel bölgeleri ve Flutter öğelerini 01'in ortak genişliğine hizala.
            final scale = width / _referenceWidth;
            return SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  height: _referenceHeight * scale,
                  child: FittedBox(
                    child: SizedBox(
                      width: _referenceWidth,
                      height: _referenceHeight,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 628,
                            child: Image.asset(
                              '$_art/brand_header.png',
                              fit: BoxFit.fill,
                              semanticLabel: 'DEKORA',
                            ),
                          ),
                          // Önceki slogan marka görselinin krem alanına gömülü.
                          const Positioned(
                            top: 496,
                            left: 112,
                            right: 112,
                            height: 57,
                            child: ColoredBox(
                              color: Color(0xFFFCF5ED),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Hayal Et. Tasarla. Yaşa.',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      color: Color(0xFF30231D),
                                      fontFamily: 'serif',
                                      fontSize: 48,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 634,
                            left: 32,
                            right: 32,
                            height: 394,
                            child: _RoleCard(
                              artwork: 'customer',
                              photoTop: 5,
                              photoHeight: 385,
                              iconTop: 51,
                              iconWidth: 105,
                              iconHeight: 88,
                              heading: 'Müşteri olarak\ndevam et',
                              action: 'Müşteri olarak devam et',
                              onPressed: onCustomer,
                            ),
                          ),
                          Positioned(
                            top: 1064,
                            left: 32,
                            right: 32,
                            height: 392,
                            child: _RoleCard(
                              artwork: 'organizer',
                              photoTop: 5,
                              photoHeight: 383,
                              iconTop: 51,
                              iconWidth: 113,
                              iconHeight: 85,
                              heading: 'Organizatör\nolarak devam et',
                              action: 'Organizatör olarak devam et',
                              onPressed: onOrganizer,
                            ),
                          ),
                          const Positioned(
                            top: 1501,
                            left: 32,
                            right: 32,
                            height: 49,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: _gold,
                                    size: 42,
                                  ),
                                  SizedBox(width: 13),
                                  Text(
                                    'Bu cihazda rolünü değiştirebilirsin.',
                                    style: TextStyle(
                                      color: Color(0xFF30231D),
                                      fontFamily: 'serif',
                                      fontSize: 30,
                                    ),
                                  ),
                                ],
                              ),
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
    ),
  );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.artwork,
    required this.photoTop,
    required this.photoHeight,
    required this.iconTop,
    required this.iconWidth,
    required this.iconHeight,
    required this.heading,
    required this.action,
    required this.onPressed,
  });

  final String artwork;
  final double photoTop;
  final double photoHeight;
  final double iconTop;
  final double iconWidth;
  final double iconHeight;
  final String heading;
  final String action;
  final VoidCallback onPressed;

  static const _burgundy = Color(0xFF79182A);
  static const _border = BorderRadius.all(Radius.circular(38));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: _border,
      boxShadow: [
        BoxShadow(
          color: Color(0x257E6242),
          offset: Offset(0, 7),
          blurRadius: 14,
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: _border,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFAEFE1), Color(0xFFFCF5EC)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: photoTop,
            width: 427,
            height: photoHeight,
            child: Image.asset(
              '${RoleSelectionPage._art}/${artwork}_photo.png',
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: _border,
                  border: Border.all(
                    color: const Color(0xFFC58D42),
                    width: 1.6,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2.3),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 596 - iconWidth / 2,
            top: iconTop,
            width: iconWidth,
            height: iconHeight,
            child: Image.asset(
              '${RoleSelectionPage._art}/${artwork}_icon.png',
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            top: 146,
            left: 404,
            right: 47,
            height: 112,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                heading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _burgundy,
                  fontFamily: 'serif',
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  height: 1.14,
                ),
              ),
            ),
          ),
          Positioned(
            left: 373,
            right: 24,
            bottom: 41,
            height: 70,
            child: TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFFF8EE),
                backgroundColor: _burgundy,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 26, right: 63),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        action,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 29,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 29,
                    top: 13,
                    bottom: 13,
                    child: Icon(Icons.chevron_right, size: 44),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
