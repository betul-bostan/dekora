import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bottom_menu_icons.dart';
import 'customer_bottom_menu.dart';

const _cream = Color(0xfffaf3e9);
const _burgundy = Color(0xff761329);
const _gold = Color(0xffa8752b);
const _ink = Color(0xff302721);
const _line = Color(0xffd7c8b6);
const _floralPhoto = 'assets/event_selection/soz_nisan.png';

TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
  color: color,
  fontFamily: 'serif',
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.12,
);

class ProfileMenuAction {
  const ProfileMenuAction({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.organizer,
    required this.profile,
    required this.onEdit,
    required this.onRoleSelected,
    required this.onNavigate,
    required this.actions,
    required this.additionalActions,
    super.key,
  });

  final bool organizer;
  final Future<Map<String, dynamic>> profile;
  final ValueChanged<Map<String, dynamic>> onEdit;
  final ValueChanged<bool> onRoleSelected;
  final ValueChanged<int> onNavigate;
  final List<ProfileMenuAction> actions;
  final List<ProfileMenuAction> additionalActions;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xfff3ede5),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: _cream,
      bottomNavigationBar: organizer
          ? _navigation()
          : CustomerBottomMenu(
              selected: SuggestionDestination.profile,
              onNavigate: (destination) => onNavigate(switch (destination) {
                SuggestionDestination.home => 0,
                SuggestionDestination.events => 1,
                SuggestionDestination.profile => 2,
                SuggestionDestination.room => 3,
              }),
              background: _cream,
              foreground: _burgundy,
              border: _line,
            ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, limits) {
            final width = limits.maxWidth.clamp(0.0, 560.0);
            final s = width / 898;
            return Center(
              child: SizedBox(
                width: width,
                height: limits.maxHeight,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _header(s),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        23 * s,
                        35 * s,
                        23 * s,
                        30 * s,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (organizer) ...[
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 26 * s),
                              child: _roleSelector(s),
                            ),
                            SizedBox(height: 39 * s),
                          ],
                          FutureBuilder(
                            future: profile,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return const Text(
                                  'Profil bilgileri okunamadı.',
                                );
                              }
                              if (!snapshot.hasData) {
                                return const LinearProgressIndicator();
                              }
                              final details = snapshot.data!;
                              return _profileCard(details, s);
                            },
                          ),
                          SizedBox(height: 36 * s),
                          for (final action in actions)
                            Padding(
                              padding: EdgeInsets.only(bottom: 24 * s),
                              child: _menuRow(action, s),
                            ),
                          SizedBox(height: 12 * s),
                          _localNote(s),
                          for (final action in additionalActions)
                            Padding(
                              padding: EdgeInsets.only(top: 24 * s),
                              child: _menuRow(action, s),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _header(double s) => Stack(
    children: [
      Positioned(left: 0, top: 3 * s, child: _flowerCorner(s, left: true)),
      Positioned(right: 0, top: 4 * s, child: _flowerCorner(s, left: false)),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ornament(s, petalHeight: 54, lineWidth: 65),
          SizedBox(height: 6 * s),
          Text(
            'DEKORA',
            textAlign: TextAlign.center,
            style: _serif(72 * s).copyWith(
              letterSpacing: 2 * s,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
          Text(
            'ETKİNLİK DEKORASYONU',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _gold,
              letterSpacing: 5 * s,
              fontSize: 19 * s,
            ),
          ),
          SizedBox(height: 42 * s),
          Text('Profil', textAlign: TextAlign.center, style: _serif(82 * s)),
          SizedBox(height: 12 * s),
          _ornament(s, petalHeight: 27, lineWidth: 108),
        ],
      ),
    ],
  );

  Widget _ornament(
    double s, {
    required double petalHeight,
    required double lineWidth,
  }) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      SizedBox(
        width: lineWidth * s,
        height: 8 * s,
        child: const Divider(color: _gold),
      ),
      SizedBox(width: 14 * s),
      SizedBox(
        width: petalHeight * 1.5 * s,
        height: petalHeight * s,
        child: const CustomPaint(painter: _ProfileLotus()),
      ),
      SizedBox(width: 14 * s),
      SizedBox(
        width: lineWidth * s,
        height: 8 * s,
        child: const Divider(color: _gold),
      ),
    ],
  );

  Widget _flowerCorner(double s, {required bool left}) => SizedBox(
    width: (left ? 190 : 180) * s,
    height: (left ? 188 : 245) * s,
    child: ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: left ? Alignment.topLeft : Alignment.topRight,
        end: left ? Alignment.bottomRight : Alignment.bottomLeft,
        colors: const [Colors.white, Colors.white, Colors.transparent],
        stops: const [0, .22, .88],
      ).createShader(bounds),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: left ? -18 * s : null,
            right: left ? null : -19 * s,
            top: -(left ? 99 : 84) * s,
            width: 850 * s,
            height: (850 * 270 / 410) * s,
            child: Image.asset(_floralPhoto, excludeFromSemantics: true),
          ),
        ],
      ),
    ),
  );

  Widget _roleSelector(double s) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xfff7ede0),
      borderRadius: BorderRadius.circular(56 * s),
      border: Border.all(color: const Color(0xffad977b), width: 2.2 * s),
    ),
    child: Padding(
      padding: EdgeInsets.all(4 * s),
      child: Row(
        children: [
          _roleOption(s, false, 'Müşteri', Icons.person_outline),
          _roleOption(s, true, 'Organizatör', Icons.storefront_outlined),
        ],
      ),
    ),
  );

  Widget _roleOption(double s, bool role, String label, IconData icon) {
    final selected = organizer == role;
    final foreground = selected ? Colors.white : _ink;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: TextButton(
          onPressed: () {
            if (!selected) onRoleSelected(role);
          },
          style: TextButton.styleFrom(
            backgroundColor: selected ? _burgundy : Colors.transparent,
            foregroundColor: foreground,
            shape: const StadiumBorder(),
            minimumSize: Size(0, 90 * s),
            padding: EdgeInsets.symmetric(horizontal: 8 * s, vertical: 9 * s),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 52 * s, color: selected ? Colors.white : _gold),
              SizedBox(width: 20 * s),
              Flexible(
                child: Text(
                  label,
                  style: _serif(35 * s, color: foreground).copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileCard(Map<String, dynamic> details, double s) {
    final name = details['name'];
    final phone = details['phone'];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xfffaf4eb),
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(32 * s),
      ),
      child: Padding(
        padding: EdgeInsets.all(23 * s),
        child: Row(
          children: [
            Expanded(
              flex: 267,
              child: AspectRatio(
                aspectRatio: 267 / 347,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(31 * s),
                  child: Image.asset(
                    _floralPhoto,
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            SizedBox(width: 30 * s),
            Expanded(
              flex: 510,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    organizer && name is String && name.trim().isNotEmpty
                        ? name
                        : 'Yerel Profil',
                    style: _serif(52 * s),
                  ),
                  if (!organizer && name is String && name.trim().isNotEmpty)
                    Text(name, style: _serif(32 * s, color: _ink)),
                  SizedBox(height: 25 * s),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, color: _gold, size: 48 * s),
                      SizedBox(width: 20 * s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'İletişim Telefonu',
                              style: TextStyle(color: _ink, fontSize: 27 * s),
                            ),
                            SizedBox(height: 5 * s),
                            Text(
                              phone is String && phone.trim().isNotEmpty
                                  ? phone
                                  : 'Telefon eklenmedi',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 32 * s,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 31 * s),
                  OutlinedButton.icon(
                    onPressed: () => onEdit(details),
                    icon: Icon(Icons.edit_outlined, size: 40 * s),
                    label: Text(
                      'İletişim bilgilerini düzenle',
                      style: TextStyle(
                        fontSize: 29 * s,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _burgundy,
                      side: BorderSide(color: _burgundy, width: 2 * s),
                      minimumSize: Size(0, 83 * s),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12 * s,
                        vertical: 8 * s,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22 * s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(ProfileMenuAction action, double s) {
    final radius = BorderRadius.circular(29 * s);
    return Material(
      color: const Color(0xfffaf4eb),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: _line),
        borderRadius: radius,
      ),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 132 * s),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 34 * s, vertical: 16 * s),
            child: Row(
              children: [
                Icon(action.icon, color: _gold, size: 67 * s),
                SizedBox(width: 57 * s),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(action.title, style: _serif(39 * s)),
                      if (action.subtitle case final subtitle?) ...[
                        SizedBox(height: 4 * s),
                        Text(
                          subtitle,
                          style: TextStyle(color: _ink, fontSize: 27 * s),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 12 * s),
                Icon(Icons.chevron_right, color: _burgundy, size: 38 * s),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _localNote(double s) => Container(
    padding: EdgeInsets.symmetric(horizontal: 37 * s, vertical: 20 * s),
    decoration: BoxDecoration(
      color: const Color(0xfff2e6d6),
      borderRadius: BorderRadius.circular(24 * s),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: _gold, size: 43 * s),
        SizedBox(width: 39 * s),
        Expanded(
          child: Text(
            'Yerel profil; çevrimiçi hesap değildir.',
            style: TextStyle(
              color: _ink,
              fontSize: 29 * s,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _navigation() => DecoratedBox(
    decoration: const BoxDecoration(
      color: _cream,
      border: Border(top: BorderSide(color: _line)),
    ),
    child: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, limits) {
          final width = limits.maxWidth.clamp(0.0, 560.0);
          final s = width / 898;
          return Center(
            heightFactor: 1,
            child: SizedBox(
              width: width,
              child: Row(
                children: [
                  _navItem(
                    s,
                    0,
                    organizer ? 'Katalog' : 'Keşfet',
                    organizer
                        ? BottomMenuIcons.catalog
                        : BottomMenuIcons.explore,
                  ),
                  _navItem(
                    s,
                    1,
                    organizer ? 'Talepler' : 'Tasarımlarım',
                    organizer
                        ? BottomMenuIcons.requests
                        : BottomMenuIcons.designs,
                  ),
                  _navItem(s, 2, 'Profil', BottomMenuIcons.profile),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _navItem(double s, int index, String label, IconData icon) {
    final selected = index == 2;
    final color = selected ? _burgundy : const Color(0xff5c5753);
    return Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22 * s, 11 * s, 22 * s, 7 * s),
        child: Material(
          color: selected ? const Color(0xffedd7d2) : Colors.transparent,
          shape: const StadiumBorder(),
          child: Semantics(
            selected: selected,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onNavigate(index),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8 * s),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 48 * s, color: color),
                    SizedBox(height: 2 * s),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28 * s,
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileLotus extends CustomPainter {
  const _ProfileLotus();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 82, size.height / 54);
    final paint = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeJoin = StrokeJoin.round;
    final petals = Path()
      ..moveTo(41, 49)
      ..quadraticBezierTo(23, 21, 41, 2)
      ..quadraticBezierTo(58, 20, 41, 49)
      ..moveTo(39, 49)
      ..quadraticBezierTo(10, 44, 9, 19)
      ..quadraticBezierTo(28, 20, 35, 38)
      ..moveTo(43, 49)
      ..quadraticBezierTo(72, 44, 73, 19)
      ..quadraticBezierTo(54, 20, 47, 38)
      ..moveTo(37, 50)
      ..quadraticBezierTo(19, 57, 2, 47)
      ..quadraticBezierTo(14, 36, 25, 44)
      ..moveTo(45, 50)
      ..quadraticBezierTo(63, 57, 80, 47)
      ..quadraticBezierTo(68, 36, 57, 44);
    canvas.drawPath(petals, paint);
  }

  @override
  bool shouldRepaint(covariant _ProfileLotus oldDelegate) => false;
}
