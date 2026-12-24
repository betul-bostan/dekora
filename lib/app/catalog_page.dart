import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../editor/catalog_product.dart';
import 'bottom_menu_icons.dart';

const _cream = Color(0xfffaf4ec);
const _burgundy = Color(0xff741329);
const _gold = Color(0xffb7883c);
const _ink = Color(0xff292421);
const _muted = Color(0xff585756);
const _line = Color(0xffd9cec0);

TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
  color: color,
  fontFamily: 'serif',
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.12,
);

class CatalogPage extends StatelessWidget {
  const CatalogPage({
    required this.catalog,
    required this.eventFilter,
    required this.onFilterChanged,
    required this.onAdd,
    required this.onShare,
    required this.onImport,
    required this.onEdit,
    required this.onNavigate,
    super.key,
  });

  final Future<List<CatalogProduct>> catalog;
  final String? eventFilter;
  final ValueChanged<String?> onFilterChanged;
  final VoidCallback onAdd;
  final VoidCallback onShare;
  final VoidCallback? onImport;
  final ValueChanged<CatalogProduct> onEdit;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xff202020),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: _cream,
      bottomNavigationBar: _navigation(),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, limits) {
            final width = limits.maxWidth.clamp(0.0, 560.0);
            final s = width / 900;
            final textScale = (MediaQuery.textScalerOf(context).scale(18) / 18)
                .clamp(1.0, double.infinity);
            return Center(
              child: SizedBox(
                width: width,
                height: limits.maxHeight,
                child: FutureBuilder(
                  future: catalog,
                  builder: (context, snapshot) {
                    final products = snapshot.data
                        ?.where(
                          (product) =>
                              eventFilter == null ||
                              product.event == eventFilter,
                        )
                        .toList();
                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(child: _header(s)),
                        if (snapshot.hasError)
                          const SliverToBoxAdapter(
                            child: Center(
                              child: Text('Firma kataloğu okunamadı.'),
                            ),
                          )
                        else if (snapshot.connectionState !=
                                ConnectionState.done ||
                            products == null)
                          const SliverToBoxAdapter(
                            child: LinearProgressIndicator(),
                          )
                        else if (products.isEmpty)
                          const SliverToBoxAdapter(
                            child: Center(
                              child: Text('Bu seçimde henüz ürün yok.'),
                            ),
                          )
                        else
                          for (final event in eventNames)
                            for (final category in productCategories)
                              if (products
                                      .where(
                                        (p) =>
                                            p.event == event &&
                                            p.category == category,
                                      )
                                      .toList()
                                  case final group when group.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      22 * s,
                                      12 * s,
                                      22 * s,
                                      14 * s,
                                    ),
                                    child: Text(
                                      eventFilter == null
                                          ? '$event · $category'
                                          : category,
                                      style: _serif(34 * s),
                                    ),
                                  ),
                                ),
                                SliverPadding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 19 * s,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 24 * s,
                                          crossAxisSpacing: 24 * s,
                                          mainAxisExtent:
                                              (258.0 + 151 * textScale) * s,
                                        ),
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final product = group[index];
                                      return _CatalogCard(
                                        key: ValueKey(product.id),
                                        product: product,
                                        scale: s,
                                        onEdit: () => onEdit(product),
                                      );
                                    }, childCount: group.length),
                                  ),
                                ),
                              ],
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: 14 * s,
                              bottom: 19 * s,
                            ),
                            child: TextButton.icon(
                              onPressed: onImport,
                              icon: const Icon(Icons.file_open_outlined),
                              label: const Text('Katalog Paketi İçe Aktar'),
                              style: TextButton.styleFrom(
                                foregroundColor: _burgundy,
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
          },
        ),
      ),
    ),
  );

  Widget _header(double s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _brand(s),
      SizedBox(height: 33 * s),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 35 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Firma Kataloğu', style: _serif(57 * s)),
            SizedBox(height: 4 * s),
            Text('Organizatör', style: _serif(31 * s, color: _muted)),
            SizedBox(height: 21 * s),
            Container(
              width: 104 * s,
              height: 4 * s,
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(3 * s),
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 28 * s),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 28 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: onAdd,
              icon: Icon(Icons.image_outlined, size: 49 * s),
              label: Text(
                'Fotoğraftan Ürün Ekle',
                style: _serif(35 * s, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _burgundy,
                foregroundColor: Colors.white,
                minimumSize: Size(0, 81 * s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(29 * s),
                ),
              ),
            ),
            SizedBox(height: 17 * s),
            OutlinedButton.icon(
              onPressed: onShare,
              icon: Icon(Icons.share_outlined, size: 44 * s),
              label: Text(
                'Katalog Paketini Paylaş',
                style: _serif(35 * s),
                textAlign: TextAlign.center,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _burgundy,
                side: BorderSide(color: _burgundy, width: 2.2 * s),
                minimumSize: Size(0, 81 * s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(29 * s),
                ),
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 37 * s),
      _filters(s),
      SizedBox(height: 43 * s),
    ],
  );

  Widget _brand(double s) => Column(
    children: [
      SizedBox(
        width: 80 * s,
        height: 38 * s,
        child: const CustomPaint(painter: _CatalogBrandBranch()),
      ),
      SizedBox(height: 2 * s),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 107 * s,
            child: const Divider(color: _gold),
          ),
          SizedBox(width: 70 * s),
          Flexible(
            child: Text(
              'DEKORA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontSize: 59 * s,
                letterSpacing: 3 * s,
                height: 1,
              ),
            ),
          ),
          SizedBox(width: 70 * s),
          SizedBox(
            width: 107 * s,
            child: const Divider(color: _gold),
          ),
        ],
      ),
      SizedBox(height: 6 * s),
      Text(
        'ETKİNLİK DEKORASYONLARI',
        textAlign: TextAlign.center,
        style: TextStyle(color: _ink, fontSize: 16 * s, letterSpacing: 5.5 * s),
      ),
    ],
  );

  Widget _filters(double s) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: 22 * s),
    child: Row(
      children: [
        for (final (index, event) in eventNames.indexed)
          Padding(
            padding: EdgeInsets.only(right: 20 * s),
            child: SizedBox(
              width: (index == 0 ? 235 : 292) * s,
              child: _filter(event, s),
            ),
          ),
      ],
    ),
  );

  Widget _filter(String event, double s) {
    final selected = eventFilter == event;
    final foreground = selected ? Colors.white : _ink;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: () => onFilterChanged(selected ? null : event),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? _burgundy : _cream,
          foregroundColor: foreground,
          side: BorderSide(
            color: selected ? _burgundy : const Color(0xffcbbdad),
          ),
          minimumSize: Size(0, 66 * s),
          padding: EdgeInsets.symmetric(horizontal: 9 * s, vertical: 8 * s),
          shape: const StadiumBorder(),
        ),
        child: Text(
          event,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _serif(28 * s, color: foreground),
        ),
      ),
    );
  }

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
          final s = width / 900;
          return Center(
            heightFactor: 1,
            child: SizedBox(
              width: width,
              child: Row(
                children: [
                  _navItem(s, 0, 'Katalog', BottomMenuIcons.catalog),
                  _navItem(s, 1, 'Talepler', BottomMenuIcons.requests),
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
    final selected = index == 0;
    final color = selected ? _burgundy : _muted;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: InkWell(
          onTap: () => onNavigate(index),
          child: Padding(
            padding: EdgeInsets.fromLTRB(10 * s, 16 * s, 10 * s, 15 * s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 47 * s, color: color),
                SizedBox(height: 5 * s),
                Text(label, style: _serif(28 * s, color: color)),
                SizedBox(height: 11 * s),
                Container(
                  width: 162 * s,
                  height: 7 * s,
                  decoration: BoxDecoration(
                    color: selected ? _burgundy : Colors.transparent,
                    borderRadius: BorderRadius.circular(5 * s),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.product,
    required this.scale,
    required this.onEdit,
    super.key,
  });

  final CatalogProduct product;
  final double scale;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30 * s),
      side: const BorderSide(color: _line),
    );
    final price = priceLabel(product.price)
        .replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+(?:,| TL))'), (_) => '.');
    return Material(
      color: _cream,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 258 * s,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: const Color(0xffeddfcf),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        11 * s,
                        10 * s,
                        11 * s,
                        5 * s,
                      ),
                      child: Image.memory(
                        product.png,
                        fit: BoxFit.contain,
                        semanticLabel: '${product.name} ürün kesiti',
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16 * s,
                    left: 15 * s,
                    right: 90 * s,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xfff7deb1),
                          borderRadius: BorderRadius.circular(30 * s),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14 * s,
                            vertical: 6 * s,
                          ),
                          child: Text(
                            'Stok: ${product.stock}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _ink,
                              fontSize: 21 * s,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12 * s,
                    right: 13 * s,
                    child: IconButton(
                      onPressed: onEdit,
                      tooltip: 'Düzenle',
                      icon: Icon(Icons.edit_outlined, size: 34 * s),
                      style: IconButton.styleFrom(
                        minimumSize: Size.square(54 * s),
                        padding: EdgeInsets.all(8 * s),
                        backgroundColor: _cream,
                        foregroundColor: _burgundy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13 * s),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(25 * s, 9 * s, 15 * s, 8 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _serif(33 * s, color: _ink),
                    ),
                    Row(
                      children: [
                        Expanded(child: _colors(s)),
                        SizedBox(width: 5 * s),
                        Flexible(child: _availability(s)),
                      ],
                    ),
                    Text(
                      price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _serif(36 * s),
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

  Widget _colors(double s) {
    if (product.colors.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      alignment: Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          for (final name in product.colors)
            Padding(
              padding: EdgeInsets.only(right: 8 * s),
              child: Tooltip(
                message: name,
                child: Container(
                  width: 25 * s,
                  height: 25 * s,
                  decoration: BoxDecoration(
                    color: Color(catalogColors[name]!),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xffab9c89),
                      width: 1.2 * s,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _availability(double s) {
    final available = product.available && product.stock > 0;
    final label = !product.available
        ? 'Kullanılamaz'
        : product.stock == 0
        ? 'Stokta yok'
        : 'Kullanılabilir';
    final color = available ? const Color(0xff38613b) : const Color(0xff785031);
    return FittedBox(
      alignment: Alignment.centerRight,
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: available ? const Color(0xffe5efdc) : const Color(0xfff3e4d7),
          borderRadius: BorderRadius.circular(30 * s),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 7 * s, vertical: 4 * s),
          child: Row(
            children: [
              Icon(
                available ? Icons.check_circle : Icons.info_outline,
                size: 17 * s,
                color: color,
              ),
              SizedBox(width: 5 * s),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 21 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogBrandBranch extends CustomPainter {
  const _CatalogBrandBranch();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80, size.height / 38);
    final fill = Paint()..color = _gold;
    final stroke = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(
      Path()
        ..moveTo(2, 34)
        ..quadraticBezierTo(29, 17, 75, 13),
      stroke,
    );
    for (final (x, y, angle, length) in const [
      (17.0, 26.0, -1.12, 24.0),
      (19.0, 26.0, .58, 24.0),
      (33.0, 21.0, -1.02, 24.0),
      (37.0, 20.0, .56, 24.0),
      (50.0, 17.0, .40, 28.0),
      (50.0, 17.0, -.24, 28.0),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(length / 2, -10, length, 0)
          ..quadraticBezierTo(length / 2, 7, 0, 0),
        fill,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CatalogBrandBranch oldDelegate) => false;
}
