import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/bottom_menu_icons.dart';
import 'catalog_product.dart';
import 'design_review_pages.dart' show SuggestionDestination;
import 'design_store.dart';

const _cream = Color(0xfffaf4ec);
const _paper = Color(0xfffcf7f1);
const _burgundy = Color(0xff76152b);
const _gold = Color(0xffb8883e);
const _ink = Color(0xff342923);
const _muted = Color(0xff625c58);
const _line = Color(0xffdacbb7);

TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
  color: color,
  fontFamily: 'serif',
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.08,
);

class SavedDesignsPage extends StatefulWidget {
  const SavedDesignsPage({
    required this.store,
    this.onNew,
    this.onNavigate,
    super.key,
  });

  final DesignStore store;
  final Future<void> Function()? onNew;
  final ValueChanged<SuggestionDestination>? onNavigate;

  @override
  State<SavedDesignsPage> createState() => _SavedDesignsPageState();
}

class _SavedDesignsPageState extends State<SavedDesignsPage> {
  late Future<List<SavedDesign>> _designs;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _designs = widget.store.list();
  }

  void _reload() => setState(() => _designs = widget.store.list());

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
      bottomNavigationBar: _navigation(),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, limits) {
            final width = limits.maxWidth.clamp(0.0, 560.0);
            final s = width / 909;
            return Center(
              child: SizedBox(
                width: width,
                height: limits.maxHeight,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _header(s),
                    Padding(
                      padding: EdgeInsets.fromLTRB(29 * s, 0, 29 * s, 32 * s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 13 * s),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tasarımlarım', style: _serif(80 * s)),
                                SizedBox(height: 12 * s),
                                Text(
                                  'Kaydettiğiniz dekor tasarımlarını burada görüntüleyebilir, '
                                  'düzenleyebilir ve dilediğiniz zaman yeniden açabilirsiniz.',
                                  style: TextStyle(
                                    color: const Color(0xff4e4945),
                                    fontSize: 31 * s,
                                    height: 1.32,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 46 * s),
                          if (widget.onNew != null) ...[
                            _newButton(s),
                            SizedBox(height: 32 * s),
                          ],
                          _search(s),
                          SizedBox(height: 38 * s),
                          _savedDesigns(s),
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
      Positioned(
        left: 0,
        top: 0,
        width: 216 * s,
        height: 172 * s,
        child: const CustomPaint(painter: _SavedDesignBranch()),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(32 * s, 16 * s, 32 * s, 39 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'DEKORA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontSize: 65 * s,
                letterSpacing: 2 * s,
                height: 1,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 54 * s,
                  child: const Divider(color: _gold),
                ),
                SizedBox(
                  width: 79 * s,
                  height: 25 * s,
                  child: const CustomPaint(
                    painter: _SavedDesignBranch(horizontal: true),
                  ),
                ),
                SizedBox(
                  width: 54 * s,
                  child: const Divider(color: _gold),
                ),
              ],
            ),
            SizedBox(height: 8 * s),
            Text(
              'ETKİNLİK DEKORASYONU',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _ink,
                fontSize: 20 * s,
                letterSpacing: 5 * s,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _newButton(double s) => FilledButton.icon(
    onPressed: () async {
      await widget.onNew!();
      if (mounted) _reload();
    },
    style: FilledButton.styleFrom(
      backgroundColor: _burgundy,
      foregroundColor: Colors.white,
      minimumSize: Size(0, 104 * s),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24 * s),
      ),
    ),
    icon: Icon(Icons.add, size: 53 * s),
    label: Text('Yeni Tasarım', style: _serif(42 * s, color: Colors.white)),
  );

  Widget _search(double s) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(24 * s),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      onChanged: (text) => setState(() => _query = text.trim().toLowerCase()),
      style: TextStyle(color: _ink, fontSize: 32 * s),
      decoration: InputDecoration(
        hintText: 'Tasarım ara...',
        hintStyle: TextStyle(color: _muted, fontSize: 32 * s),
        prefixIcon: Icon(Icons.search, size: 43 * s, color: _muted),
        prefixIconConstraints: BoxConstraints(minWidth: 104 * s),
        contentPadding: EdgeInsets.symmetric(vertical: 23 * s),
        enabledBorder: border(const Color(0xffbbae9f)),
        focusedBorder: border(_burgundy),
      ),
    );
  }

  Widget _savedDesigns(double s) => FutureBuilder<List<SavedDesign>>(
    future: _designs,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Column(
          children: [
            const Text(
              'Kayıtlı tasarımlar okunamadı. Kayıtlar değiştirilmedi.',
            ),
            TextButton(onPressed: _reload, child: const Text('Tekrar dene')),
          ],
        );
      }
      final designs = snapshot.data!
          .where((design) => design.name.toLowerCase().contains(_query))
          .toList();
      if (designs.isEmpty) {
        return Center(
          child: Text(
            _query.isEmpty
                ? 'Henüz kayıtlı tasarım yok.'
                : 'Tasarım bulunamadı.',
          ),
        );
      }
      return Column(
        children: [
          for (final design in designs)
            Padding(
              padding: EdgeInsets.only(bottom: 24 * s),
              child: _SavedDesignCard(
                key: ValueKey('saved-design-${design.id}'),
                design: design,
                scale: s,
                onEdit: () => Navigator.of(context).pop(design),
              ),
            ),
        ],
      );
    },
  );

  Widget _navigation() => DecoratedBox(
    decoration: const BoxDecoration(
      color: _paper,
      border: Border(top: BorderSide(color: _line)),
    ),
    child: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, limits) {
          final width = limits.maxWidth.clamp(0.0, 560.0);
          final s = width / 909;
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
    final selected = destination == SuggestionDestination.events;
    final color = selected ? _burgundy : _muted;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: selected || widget.onNavigate == null
            ? null
            : () => widget.onNavigate!(destination),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12 * s, 13 * s, 12 * s, 5 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 49 * s),
              SizedBox(height: 5 * s),
              Text(
                label,
                style: selected
                    ? _serif(31 * s)
                    : TextStyle(color: color, fontSize: 29 * s),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 12 * s),
              Container(
                width: 230 * s,
                height: 10 * s,
                decoration: BoxDecoration(
                  color: selected ? _burgundy : Colors.transparent,
                  borderRadius: BorderRadius.circular(8 * s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedDesignCard extends StatelessWidget {
  const _SavedDesignCard({
    required this.design,
    required this.scale,
    required this.onEdit,
    super.key,
  });

  final SavedDesign design;
  final double scale;
  final VoidCallback onEdit;

  String _dateLabel() {
    // Yerel editör, tasarım kimliğini ilk taslak açılışında zaman damgasından üretir.
    final timestamp = int.tryParse(design.id);
    if (timestamp == null ||
        timestamp < DateTime.utc(2000).microsecondsSinceEpoch ||
        timestamp >= DateTime.utc(2100).microsecondsSinceEpoch) {
      return 'Tarih bilinmiyor';
    }
    final date = DateTime.fromMicrosecondsSinceEpoch(timestamp);
    const months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _totalLabel() {
    final priced = design.placements.entries
        .where((entry) => entry.key.unitPrice != null)
        .toList();
    if (priced.isEmpty && design.placements.isNotEmpty) {
      return 'Fiyat bilinmiyor';
    }
    final total = priced.fold(
      0,
      (sum, entry) => sum + entry.key.unitPrice! * entry.value.quantity,
    );
    final amount = priceLabel(total)
        .replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+(?:,| TL))'), (_) => '.');
    return priced.length == design.placements.length
        ? amount
        : '$amount (bilinen)';
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final radius = BorderRadius.circular(23 * s);
    final placeholder = ColoredBox(
      color: const Color(0xffeee2d6),
      child: Center(
        child: Icon(Icons.layers_outlined, color: _gold, size: 50 * s),
      ),
    );
    return Material(
      color: _paper,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: _line),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onEdit,
        child: Padding(
          padding: EdgeInsets.fromLTRB(22 * s, 29 * s, 24 * s, 23 * s),
          child: Row(
            children: [
              Expanded(
                flex: 350,
                child: AspectRatio(
                  aspectRatio: 350 / 310,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18 * s),
                    child: switch (design.previewPng) {
                      final png? => Image.memory(
                        png,
                        fit: BoxFit.cover,
                        semanticLabel: 'Kaydedilmiş tasarım önizlemesi',
                        errorBuilder: (_, _, _) => placeholder,
                      ),
                      null => placeholder,
                    },
                  ),
                ),
              ),
              SizedBox(width: 40 * s),
              Expanded(
                flex: 416,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            design.name,
                            style: _serif(44 * s),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PopupMenuButton<bool>(
                          tooltip: 'Tasarım işlemleri',
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.more_horiz,
                            color: _burgundy,
                            size: 44 * s,
                          ),
                          style: IconButton.styleFrom(
                            minimumSize: Size.square(48 * s),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onSelected: (_) => onEdit(),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: true, child: Text('Düzenle')),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 18 * s),
                    _detail(Icons.calendar_month_outlined, _dateLabel(), s),
                    SizedBox(height: 10 * s),
                    _detail(Icons.sell_outlined, _totalLabel(), s, bold: true),
                    SizedBox(height: 14 * s),
                    const Divider(color: _line, height: 1),
                    TextButton.icon(
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        foregroundColor: _burgundy,
                        padding: EdgeInsets.symmetric(horizontal: 5 * s),
                      ),
                      icon: Icon(Icons.edit_outlined, size: 41 * s),
                      label: Text('Düzenle', style: _serif(36 * s)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String text, double s, {bool bold = false}) =>
      Row(
        children: [
          Icon(icon, size: 35 * s, color: _gold),
          SizedBox(width: 18 * s),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: bold ? const Color(0xff191614) : _ink,
                fontSize: (bold ? 34 : 30) * s,
                fontWeight: bold ? FontWeight.bold : FontWeight.w400,
              ),
            ),
          ),
        ],
      );
}

class _SavedDesignBranch extends CustomPainter {
  const _SavedDesignBranch({this.horizontal = false});

  final bool horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 210, size.height / (horizontal ? 50 : 172));
    final stroke = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final branch = horizontal
        ? (Path()
            ..moveTo(0, 25)
            ..quadraticBezierTo(108, 18, 210, 25))
        : (Path()
            ..moveTo(0, 170)
            ..cubicTo(31, 81, 138, 82, 164, 2));
    canvas.drawPath(branch, stroke);
    final leaves = horizontal
        ? const [
            (28.0, 24.0, -.65),
            (58.0, 23.0, .6),
            (91.0, 22.0, -.55),
            (115.0, 22.0, .6),
            (140.0, 22.0, -.55),
            (169.0, 23.0, .5),
          ]
        : const [
            (7.0, 155.0, -.8),
            (19.0, 125.0, .1),
            (39.0, 102.0, -1.39),
            (69.0, 85.0, -.9),
            (91.0, 73.0, .18),
          (121.0, 55.0, -1.0),
            (151.0, 29.0, .16),
          ];
    for (final (x, y, angle) in leaves) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final length = horizontal ? 32.0 : 55.0;
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(length / 2, -13, length, 0)
          ..quadraticBezierTo(length / 2, 13, 0, 0)
          ..lineTo(length, 0),
        stroke,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SavedDesignBranch oldDelegate) =>
      horizontal != oldDelegate.horizontal;
}
