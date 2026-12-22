import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../editor/catalog_product.dart';
import 'bottom_menu_icons.dart';
import 'delivery_store.dart';

const _cream = Color(0xfffaf4ec);
const _burgundy = Color(0xff76152b);
const _ink = Color(0xff302824);
const _muted = Color(0xff625d59);
const _gold = Color(0xffae8135);
const _line = Color(0xffdacbb9);

TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
  color: color,
  fontFamily: 'serif',
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.12,
);

String _price(int cents) =>
    priceLabel(cents)
        .replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+(?:,| TL))'), (_) => '.');

class RequestsPage extends StatelessWidget {
  const RequestsPage({
    required this.requests,
    required this.onImport,
    required this.onNavigate,
    super.key,
  });

  final Future<List<ImportedRequest>> requests;
  final VoidCallback? onImport;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: _cream,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: _cream,
      bottomNavigationBar: _navigation(),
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
                  padding: EdgeInsets.fromLTRB(26 * s, 0, 26 * s, 42 * s),
                  children: [
                    _brand(s),
                    SizedBox(height: 51 * s),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12 * s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Talepler', style: _serif(70 * s)),
                          SizedBox(height: 15 * s),
                          Text(
                            'İçe aktardığınız paket taleplerini inceleyin ve planlayın.',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 32 * s,
                              height: 1.24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 41 * s),
                    FilledButton.icon(
                      onPressed: onImport,
                      icon: Icon(Icons.file_download_outlined, size: 49 * s),
                      label: Text(
                        'Talep Paketi İçe Aktar',
                        style: _serif(38 * s, color: Colors.white),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _burgundy,
                        foregroundColor: Colors.white,
                        minimumSize: Size(0, 100 * s),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24 * s),
                        ),
                      ),
                    ),
                    SizedBox(height: 38 * s),
                    FutureBuilder(
                      future: requests,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Talepler okunamadı.');
                        }
                        if (!snapshot.hasData) {
                          return const LinearProgressIndicator();
                        }
                        final imported = snapshot.data!;
                        if (imported.isEmpty) {
                          return const Text('Henüz içe aktarılmış talep yok.');
                        }
                        return Column(
                          children: [
                            for (final request in imported)
                              Padding(
                                padding: EdgeInsets.only(bottom: 24 * s),
                                child: _RequestCard(
                                  key: ValueKey(request.design.id),
                                  request: request,
                                  scale: s,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 4 * s),
                    _reservationNote(s),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _brand(double s) => Column(
    children: [
      SizedBox(
        width: 72 * s,
        height: 43 * s,
        child: const CustomPaint(painter: _BrandLeaves()),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 75 * s,
            child: const Divider(color: _gold),
          ),
          SizedBox(width: 22 * s),
          Flexible(
            child: Text(
              'DEKORA',
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontWeight: FontWeight.w600,
                fontSize: 62 * s,
                letterSpacing: 2 * s,
                height: 1,
              ),
            ),
          ),
          SizedBox(width: 22 * s),
          SizedBox(
            width: 75 * s,
            child: const Divider(color: _gold),
          ),
        ],
      ),
      SizedBox(height: 8 * s),
      Text(
        'ETKİNLİK DEKORASYONU',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'serif',
          letterSpacing: 5 * s,
          color: _ink,
          fontSize: 20 * s,
        ),
      ),
    ],
  );

  Widget _reservationNote(double s) => Container(
    padding: EdgeInsets.symmetric(horizontal: 28 * s, vertical: 15 * s),
    decoration: BoxDecoration(
      color: const Color(0xfff4e7d6),
      border: Border.all(color: const Color(0xffe5c9a6)),
      borderRadius: BorderRadius.circular(22 * s),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, size: 45 * s, color: const Color(0xff745112)),
        SizedBox(width: 27 * s),
        Expanded(
          child: Text(
            'Paket içe aktarmak stok rezervasyonu oluşturmaz.',
            style: TextStyle(color: _ink, fontSize: 29 * s),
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
    final selected = index == 1;
    final color = selected ? const Color(0xff9d1139) : _muted;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: InkWell(
          onTap: () => onNavigate(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 6 * s,
                width: 180 * s,
                decoration: BoxDecoration(
                  color: selected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(4 * s),
                ),
              ),
              SizedBox(height: 12 * s),
              Icon(icon, size: 49 * s, color: color),
              SizedBox(height: 3 * s),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 29 * s,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              SizedBox(height: 19 * s),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.scale, super.key});

  final ImportedRequest request;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final design = request.design;
    final items = design.placements.entries;
    final priced = items.where((item) => item.key.unitPrice != null).toList();
    final total = priced.fold(
      0,
      (sum, item) => sum + item.key.unitPrice! * item.value.quantity,
    );
    final estimate = priced.any((entry) => entry.key.hasEstimatedPrice)
        ? 'Tahmini '
        : '';
    final totalLabel = priced.isEmpty && items.isNotEmpty
        ? 'Fiyat bilinmiyor'
        : '$estimate${_price(total)}${priced.length < items.length ? ' (bilinen)' : ''}';
    final quantity = items.fold(0, (sum, item) => sum + item.value.quantity);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(27 * s),
      side: const BorderSide(color: _line),
    );
    final placeholder = ColoredBox(
      color: const Color(0xffeee1d3),
      child: Center(
        child: Icon(Icons.image_outlined, size: 58 * s, color: _gold),
      ),
    );

    return ExpansionTile(
      shape: shape,
      collapsedShape: shape,
      clipBehavior: Clip.antiAlias,
      backgroundColor: const Color(0xfffbf6ef),
      collapsedBackgroundColor: const Color(0xfffbf6ef),
      tilePadding: EdgeInsets.fromLTRB(27 * s, 24 * s, 23 * s, 27 * s),
      showTrailingIcon: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 7,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text('Talep #${design.id}', style: _serif(39 * s)),
                ),
              ),
              SizedBox(width: 24 * s),
              Expanded(
                flex: 5,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _status(s),
                ),
              ),
            ],
          ),
          SizedBox(height: 23 * s),
          Row(
            children: [
              Expanded(
                flex: 370,
                child: AspectRatio(
                  aspectRatio: 370 / 283,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22 * s),
                    child: switch (design.previewPng) {
                      final png? => Image.memory(
                        png,
                        fit: BoxFit.cover,
                        semanticLabel: 'Talep tasarımı önizlemesi',
                        errorBuilder: (_, _, _) => placeholder,
                      ),
                      null => placeholder,
                    },
                  ),
                ),
              ),
              SizedBox(width: 32 * s),
              Expanded(
                flex: 388,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      design.event == null
                          ? design.name
                          : '${design.event} Tasarımı',
                      style: _serif(41 * s),
                    ),
                    SizedBox(height: 9 * s),
                    Text(totalLabel, style: _serif(40 * s, color: _gold)),
                    SizedBox(height: 15 * s),
                    const Divider(color: _line),
                    _detail(
                      Icons.inventory_2_outlined,
                      'Ürün sayısı: ',
                      '$quantity',
                      s,
                    ),
                    SizedBox(height: 16 * s),
                    _detail(
                      Icons.palette_outlined,
                      'Renk onayı: ',
                      request.colorApprovalStatus ?? 'Belirtilmemiş',
                      s,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      children: [
        for (final item in items)
          ListTile(
            leading: item.key.product == null
                ? Icon(item.key.icon)
                : Image.memory(item.key.product!.png, width: 35),
            title: Text(item.key.label),
            subtitle: Text(
              '${item.value.quantity} × ${switch (item.key.unitPrice) {
                final price? => item.key.hasEstimatedPrice ? 'Tahmini ${_price(price)}' : _price(price),
                null => 'Fiyat bilinmiyor',
              }}',
            ),
            trailing: item.value.tint == null
                ? null
                : CircleAvatar(
                    radius: 9,
                    backgroundColor: Color(item.value.tint!),
                  ),
          ),
      ],
    );
  }

  Widget _status(double s) {
    final imported =
        request.status == null || request.status == 'İçe aktarıldı';
    final color = imported ? const Color(0xff185721) : const Color(0xff6e4d0d);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: imported ? const Color(0xffdcebd5) : const Color(0xfff5e6c9),
        borderRadius: BorderRadius.circular(22 * s),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22 * s, vertical: 8 * s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              imported ? Icons.check : Icons.info_outline,
              size: 33 * s,
              color: color,
            ),
            SizedBox(width: 12 * s),
            Flexible(
              child: Text(
                request.status ?? 'İçe aktarıldı',
                style: TextStyle(
                  color: color,
                  fontSize: 29 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String label, String value, double s) => Row(
    children: [
      Icon(icon, size: 37 * s, color: const Color(0xff815610)),
      SizedBox(width: 20 * s),
      Flexible(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label),
              TextSpan(
                text: value,
                style: TextStyle(
                  color: icon == Icons.palette_outlined ? _burgundy : _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          style: TextStyle(color: _ink, fontSize: 29 * s, height: 1.15),
        ),
      ),
    ],
  );
}

class _BrandLeaves extends CustomPainter {
  const _BrandLeaves();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72, size.height / 43);
    final fill = Paint()..color = const Color(0xffc99b46);
    final vein = Paint()
      ..color = _cream
      ..strokeWidth = 0.9;
    for (final (x, y, angle, length) in const [
      (24.0, 42.0, -0.9, 33.0),
      (35.0, 38.0, 0.16, 39.0),
      (44.0, 42.0, 0.88, 33.0),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-12, -length / 2, 0, -length)
          ..quadraticBezierTo(12, -length / 2, 0, 0),
        fill,
      );
      canvas.drawLine(const Offset(0, -3), Offset(0, -length + 6), vein);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BrandLeaves oldDelegate) => false;
}
