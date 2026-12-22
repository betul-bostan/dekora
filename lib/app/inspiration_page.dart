import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../editor/catalog_product.dart';
import 'customer_bottom_menu.dart';
import 'bottom_menu_icons.dart';

const _cream = Color(0xfffaf4ec);
const _burgundy = Color(0xff741329);
const _gold = Color(0xffbd944c);
const _ink = Color(0xff292524);
const _muted = Color(0xff57524e);
const _line = Color(0xffe0d6cb);

TextStyle _serif(double size) => TextStyle(
  color: _burgundy,
  fontFamily: 'serif',
  fontWeight: FontWeight.w700,
  fontSize: size,
  height: 1.08,
);

class InspirationPage extends StatefulWidget {
  const InspirationPage({
    required this.catalog,
    required this.favorites,
    required this.favoritesOnly,
    required this.onFavoritesChanged,
    required this.onFavoritesFilterChanged,
    required this.onDesign,
    required this.onNavigate,
    this.customerNavigation = true,
    super.key,
  });

  final List<CatalogProduct> catalog;
  final Set<String> favorites;
  final bool favoritesOnly;
  final ValueChanged<Set<String>> onFavoritesChanged;
  final ValueChanged<bool> onFavoritesFilterChanged;
  final ValueChanged<CatalogProduct> onDesign;
  final ValueChanged<SuggestionDestination> onNavigate;
  final bool customerNavigation;

  @override
  State<InspirationPage> createState() => _InspirationPageState();
}

class _InspirationPageState extends State<InspirationPage> {
  String? _event;
  late final Set<String> _favorites = {...widget.favorites};
  late bool _favoritesOnly = widget.favoritesOnly;

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.add(id)) _favorites.remove(id);
    });
    widget.onFavoritesChanged(Set.unmodifiable(_favorites));
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.catalog
        .where(
          (item) =>
              (_event == null || _event == item.event) &&
              (!_favoritesOnly || _favorites.contains(item.id)),
        )
        .toList();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: _cream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _cream,
        bottomNavigationBar: widget.customerNavigation
            ? CustomerBottomMenu(
                selected: SuggestionDestination.home,
                onNavigate: widget.onNavigate,
                background: _cream,
                foreground: _burgundy,
                border: _line,
              )
            : _navigation(),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, limits) {
              final width = limits.maxWidth.clamp(0.0, 560.0);
              final s = width / 887;
              return Center(
                child: SizedBox(
                  width: width,
                  height: limits.maxHeight,
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(29 * s, 0, 29 * s, 16 * s),
                    itemCount: visible.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) return _header(s);
                      if (index == visible.length + 1) {
                        return Column(
                          children: [
                            if (visible.isEmpty) _emptyState(s),
                            _note(s),
                          ],
                        );
                      }
                      final product = visible[index - 1];
                      return Padding(
                        key: ValueKey(product.id),
                        padding: EdgeInsets.only(bottom: 22 * s),
                        child: _InspirationCard(
                          product: product,
                          favorite: _favorites.contains(product.id),
                          onFavorite: () => _toggleFavorite(product.id),
                          onDesign: () => widget.onDesign(product),
                          scale: s,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(double s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: SizedBox(
          width: 60 * s,
          height: 43 * s,
          child: const CustomPaint(painter: _InspirationLotus()),
        ),
      ),
      SizedBox(height: 5 * s),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 54 * s,
            child: const Divider(color: _gold),
          ),
          SizedBox(width: 13 * s),
          Flexible(
            child: Text(
              'DEKORA',
              textAlign: TextAlign.center,
              style: _serif(
                58 * s,
              ).copyWith(fontWeight: FontWeight.w600, letterSpacing: 1.5 * s),
            ),
          ),
          SizedBox(width: 13 * s),
          SizedBox(
            width: 54 * s,
            child: const Divider(color: _gold),
          ),
        ],
      ),
      SizedBox(height: 4 * s),
      Text(
        'ETKİNLİK DEKORASYONU',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _ink,
          fontFamily: 'serif',
          letterSpacing: 5 * s,
          fontSize: 16 * s,
        ),
      ),
      SizedBox(height: 23 * s),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 13 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('İlhamlar', style: _serif(78 * s)),
            SizedBox(height: 12 * s),
            Container(
              width: 101 * s,
              height: 5 * s,
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(4 * s),
              ),
            ),
            SizedBox(height: 17 * s),
            Text(
              'Kına, nişan ve düğün organizasyonları için özenle seçilmiş dekor fikirleri.',
              style: TextStyle(color: _ink, fontSize: 31 * s, height: 1.19),
            ),
          ],
        ),
      ),
      SizedBox(height: 29 * s),
      _filters(s),
      SizedBox(height: 27 * s),
    ],
  );

  Widget _filters(double s) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.only(left: 13 * s),
    child: Row(
      children: [
        for (final event in eventNames.take(3))
          Padding(
            padding: EdgeInsets.only(right: 22 * s),
            child: _filter(
              s,
              event == 'Söz / Nişan' ? 'Nişan' : event,
              _event == event,
              () => setState(() => _event = _event == event ? null : event),
            ),
          ),
        _filter(s, 'Tümü', _event == null, () => setState(() => _event = null)),
        SizedBox(width: 22 * s),
        _filter(s, 'Favoriler', _favoritesOnly, () {
          setState(() => _favoritesOnly = !_favoritesOnly);
          widget.onFavoritesFilterChanged(_favoritesOnly);
        }),
      ],
    ),
  );

  Widget _filter(double s, String title, bool selected, VoidCallback onTap) =>
      Semantics(
        selected: selected,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? _burgundy : _cream,
            foregroundColor: selected ? Colors.white : _ink,
            side: BorderSide(color: selected ? _burgundy : _gold),
            minimumSize: Size(186 * s, 65 * s),
            shape: const StadiumBorder(),
            padding: EdgeInsets.symmetric(horizontal: 20 * s, vertical: 8 * s),
          ),
          child: Text(title, style: TextStyle(fontSize: 28 * s)),
        ),
      );

  Widget _emptyState(double s) => Column(
    children: [
      Padding(
        padding: EdgeInsets.only(bottom: 18 * s),
        child: Text(
          'Bu seçimde henüz görsel yok.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted, fontSize: 24 * s),
        ),
      ),
      if (widget.catalog.isEmpty && !_favoritesOnly && _event == null) ...[
        Text(
          'Arayüz referansı',
          style: TextStyle(color: _muted, fontSize: 23 * s),
        ),
        SizedBox(height: 12 * s),
        for (final (photo, ratio) in const [
          ('assets/inspiration/bordo_altin.png', 826 / 339),
          ('assets/inspiration/krem_cicekler.png', 826 / 290),
        ])
          Padding(
            padding: EdgeInsets.only(bottom: 20 * s),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27 * s),
              child: AspectRatio(
                aspectRatio: ratio,
                child: Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
      ],
    ],
  );

  Widget _note(double s) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 13 * s),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.info_outline, color: _gold, size: 34 * s),
        SizedBox(width: 10 * s),
        Flexible(
          child: Text(
            'Görseldeki tüm ürünler katalogda bulunmayabilir.',
            style: TextStyle(
              color: _ink,
              fontSize: 24 * s,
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
          final s = width / 887;
          return Center(
            heightFactor: 1,
            child: SizedBox(
              width: width,
              child: Row(
                children: [
                  for (final (label, icon, destination) in const [
                    (
                      'Keşfet',
                      BottomMenuIcons.explore,
                      SuggestionDestination.home,
                    ),
                    (
                      'Tasarımlarım',
                      BottomMenuIcons.designs,
                      SuggestionDestination.events,
                    ),
                    (
                      'Profil',
                      BottomMenuIcons.profile,
                      SuggestionDestination.profile,
                    ),
                  ])
                    Expanded(child: _navItem(s, label, icon, destination)),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _navItem(
    double s,
    String label,
    IconData icon,
    SuggestionDestination destination,
  ) {
    final selected = destination == SuggestionDestination.home;
    final color = selected ? _burgundy : _ink;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: () => widget.onNavigate(destination),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8 * s, 12 * s, 8 * s, 13 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44 * s, color: color),
              SizedBox(height: 5 * s),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 25 * s,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 11 * s),
              SizedBox(
                height: 5 * s,
                width: 145 * s,
                child: ColoredBox(
                  color: selected ? _burgundy : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InspirationCard extends StatelessWidget {
  const _InspirationCard({
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onDesign,
    required this.scale,
  });

  final CatalogProduct product;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onDesign;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Material(
      color: const Color(0xfffcf7f1),
      elevation: 1.5,
      shadowColor: const Color(0xff857569),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28 * s),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 826 / 339,
            child: ColoredBox(
              color: const Color(0xffeee1d4),
              child: Image.memory(
                product.png,
                fit: BoxFit.contain,
                semanticLabel: '${product.name} görseli',
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(25 * s, 7 * s, 25 * s, 19 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.name, style: _serif(45 * s)),
                          SizedBox(height: 4 * s),
                          Text(
                            'Kaynak: Yerel firma kataloğu',
                            style: TextStyle(color: _muted, fontSize: 24 * s),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onFavorite,
                      isSelected: favorite,
                      tooltip: favorite ? 'Favoriden çıkar' : 'Favoriye ekle',
                      icon: Icon(
                        Icons.favorite_border,
                        color: _burgundy,
                        size: 44 * s,
                      ),
                      selectedIcon: Icon(
                        Icons.favorite,
                        color: _burgundy,
                        size: 44 * s,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18 * s),
                FilledButton(
                  onPressed: onDesign,
                  style: FilledButton.styleFrom(
                    backgroundColor: _burgundy,
                    foregroundColor: Colors.white,
                    minimumSize: Size(0, 61 * s),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17 * s),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Bu Tarzda Tasarla',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 28 * s),
                        ),
                      ),
                      SizedBox(width: 15 * s),
                      Icon(Icons.arrow_forward, size: 31 * s),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InspirationLotus extends CustomPainter {
  const _InspirationLotus();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60, size.height / 43);
    final stroke = Paint()
      ..color = _gold
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(30, 39)
        ..quadraticBezierTo(13, 23, 30, 2)
        ..quadraticBezierTo(47, 22, 30, 39)
        ..moveTo(30, 39)
        ..quadraticBezierTo(10, 47, 1, 20)
        ..quadraticBezierTo(11, 17, 21, 26)
        ..moveTo(30, 39)
        ..quadraticBezierTo(50, 47, 59, 20)
        ..quadraticBezierTo(49, 17, 39, 26),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _InspirationLotus oldDelegate) => false;
}
