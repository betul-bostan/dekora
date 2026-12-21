import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../editor/catalog_product.dart';
import '../room_analysis/room_analysis_client.dart';
import 'bottom_menu_icons.dart';
import 'delivery_layout.dart';
import 'delivery_store.dart';

class OrganizerPhotoPage extends StatefulWidget {
  const OrganizerPhotoPage({required this.store, super.key});

  final DeliveryStore store;

  @override
  State<OrganizerPhotoPage> createState() => _OrganizerPhotoPageState();
}

class _OrganizerPhotoPageState extends State<OrganizerPhotoPage> {
  Uint8List? _source;
  String _event = eventNames.first;
  bool _picking = false;

  Future<void> _pick() async {
    setState(() => _picking = true);
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      if (await file.length() > 20 * 1024 * 1024) {
        throw const FormatException('En fazla 20 MiB fotoğraf seç.');
      }
      final data = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(data, targetWidth: 160);
      codec.dispose();
      if (mounted) setState(() => _source = data);
    } catch (_) {
      if (mounted) {
        showDeliveryMessage(context, 'JPEG veya PNG bir fotoğraf seç.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  static const _cream = Color(0xfffaf4ec);
  static const _burgundy = Color(0xff75192c);
  static const _gold = Color(0xffb7853b);
  static const _ink = Color(0xff312c2a);

  @override
  Widget build(BuildContext context) {
    final source = _source;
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
        bottomNavigationBar: _navigation(),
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
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _header(s),
                      SizedBox(height: 38 * s),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24 * s),
                        child: _preview(source, s),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          39 * s,
                          25 * s,
                          39 * s,
                          32 * s,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _eventField(s),
                            SizedBox(height: 39 * s),
                            FilledButton.icon(
                              onPressed: source == null || _picking
                                  ? null
                                  : () => Navigator.of(context).push<void>(
                                      MaterialPageRoute(
                                        builder: (_) => _PartsPage(
                                          source: source,
                                          event: _event,
                                          store: widget.store,
                                        ),
                                      ),
                                    ),
                              icon: Icon(Icons.auto_fix_high, size: 47 * s),
                              label: const Text(
                                'Parçaları Bul',
                                textAlign: TextAlign.center,
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: _burgundy,
                                foregroundColor: Colors.white,
                                minimumSize: Size(0, 88 * s),
                                textStyle: TextStyle(
                                  fontSize: 35 * s,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(27 * s),
                                ),
                              ),
                            ),
                            SizedBox(height: 22 * s),
                            OutlinedButton.icon(
                              onPressed: _picking ? null : _pick,
                              icon: Icon(Icons.image_outlined, size: 47 * s),
                              label: Text(
                                source == null
                                    ? 'Fotoğraf Seç'
                                    : 'Fotoğrafı Değiştir',
                                textAlign: TextAlign.center,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _burgundy,
                                side: BorderSide(
                                  color: _burgundy,
                                  width: 2.2 * s,
                                ),
                                minimumSize: Size(0, 88 * s),
                                textStyle: TextStyle(
                                  fontSize: 34 * s,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(27 * s),
                                ),
                              ),
                            ),
                            SizedBox(height: 39 * s),
                            _reviewNote(source, s),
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
  }

  Widget _header(double s) => Stack(
    children: [
      Positioned(
        left: 0,
        top: 35 * s,
        width: 150 * s,
        height: 122 * s,
        child: const CustomPaint(painter: _PhotoBranch()),
      ),
      Positioned(
        right: 0,
        top: 35 * s,
        width: 150 * s,
        height: 122 * s,
        child: const CustomPaint(painter: _PhotoBranch(mirrored: true)),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(24 * s, 23 * s, 24 * s, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'DEKORA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontSize: 69 * s,
                letterSpacing: 3 * s,
                height: 1,
              ),
            ),
            SizedBox(height: 10 * s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 52 * s,
                  child: const Divider(color: _gold),
                ),
                SizedBox(width: 26 * s),
                Flexible(
                  child: Text(
                    'ETKİNLİK DEKORASYONLARI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _gold,
                      fontSize: 20 * s,
                      letterSpacing: 5 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 26 * s),
                SizedBox(
                  width: 48 * s,
                  child: const Divider(color: _gold),
                ),
              ],
            ),
            SizedBox(height: 41 * s),
            Text(
              'Organizasyon Fotoğrafı',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontSize: 61 * s,
                height: 1.08,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 19 * s),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 45 * s),
              child: Text(
                'Etkinlik dekorasyonunu analiz et, ana parçaları bul ve tasarımı kendi kataloğuna ekle.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _ink, fontSize: 30 * s, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _preview(Uint8List? source, double s) => AspectRatio(
    aspectRatio: 839 / 551,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(27 * s),
      child: ColoredBox(
        color: const Color(0xffefe4d5),
        child: source == null
            ? Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: _picking ? null : _pick,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 73 * s,
                          color: _gold,
                        ),
                        SizedBox(height: 12 * s),
                        Text(
                          'Organizasyon fotoğrafı seç',
                          style: TextStyle(color: _ink, fontSize: 30 * s),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : Image.memory(
                source,
                fit: BoxFit.contain,
                cacheWidth: 1000,
                semanticLabel: 'Seçilen organizasyon fotoğrafı',
              ),
      ),
    ),
  );

  Widget _eventField(double s) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(23 * s),
      borderSide: BorderSide(color: color),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 11 * s, bottom: 13 * s),
          child: Text(
            'Etkinlik',
            style: TextStyle(
              color: _ink,
              fontSize: 32 * s,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: _event,
          isExpanded: true,
          borderRadius: BorderRadius.circular(23 * s),
          dropdownColor: _cream,
          icon: Icon(Icons.keyboard_arrow_down, color: _ink, size: 43 * s),
          style: TextStyle(
            color: _ink,
            fontSize: 34 * s,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.diamond_outlined,
              color: _gold,
              size: 45 * s,
            ),
            prefixIconConstraints: BoxConstraints(minWidth: 112 * s),
            contentPadding: EdgeInsets.fromLTRB(12 * s, 14 * s, 29 * s, 14 * s),
            enabledBorder: border(const Color(0xffbe9f77)),
            focusedBorder: border(_burgundy),
          ),
          items: [
            for (final event in eventNames)
              DropdownMenuItem(value: event, child: Text(event)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _event = value);
          },
        ),
      ],
    );
  }

  Widget _reviewNote(Uint8List? source, double s) => ClipRRect(
    borderRadius: BorderRadius.circular(21 * s),
    child: ColoredBox(
      color: const Color(0xfff3eadc),
      child: Row(
        children: [
          if (source != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(17 * s),
              child: Image.memory(
                source,
                width: 234 * s,
                height: 120 * s,
                cacheWidth: 320,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
              ),
            ),
          SizedBox(width: 30 * s),
          Icon(Icons.info_outline, color: _gold, size: 45 * s),
          SizedBox(width: 20 * s),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, 15 * s, 26 * s, 15 * s),
              child: Text(
                'Sonuçları kataloğa eklemeden önce kontrol et.',
                style: TextStyle(color: _ink, fontSize: 29 * s, height: 1.25),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _navigation() => DecoratedBox(
    decoration: const BoxDecoration(
      color: _cream,
      border: Border(top: BorderSide(color: Color(0xffcdb697))),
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
    final color = selected ? _burgundy : const Color(0xff494744);
    return Expanded(
      child: Semantics(
        selected: selected,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(index),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8 * s, 11 * s, 8 * s, 12 * s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 49 * s),
                SizedBox(height: 4 * s),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 27 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10 * s),
                SizedBox(
                  width: 148 * s,
                  height: 6 * s,
                  child: ColoredBox(
                    color: selected ? _burgundy : Colors.transparent,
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

class _PhotoBranch extends CustomPainter {
  const _PhotoBranch({this.mirrored = false});

  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 150, size.height / 122);
    if (mirrored) {
      canvas.translate(150, 0);
      canvas.scale(-1, 1);
    }
    final stroke = Paint()
      ..color = const Color(0xffb7853b)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    canvas.drawPath(
      Path()
        ..moveTo(0, 120)
        ..cubicTo(34, 102, 42, 72, 83, 49)
        ..quadraticBezierTo(103, 38, 132, 25),
      stroke,
    );
    for (final (x, y, angle, length) in const [
      (24.0, 101.0, -.1, 28.0),
      (34.0, 91.0, -1.6, 35.0),
      (47.0, 77.0, -.19, 34.0),
      (51.0, 70.0, -1.7, 41.0),
      (78.0, 52.0, .29, 36.0),
      (85.0, 48.0, -1.15, 40.0),
      (113.0, 33.0, .13, 36.0),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(length / 2, -9, length, 0)
          ..quadraticBezierTo(length / 2, 7, 0, 0)
          ..lineTo(length, 0),
        stroke,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PhotoBranch oldDelegate) =>
      mirrored != oldDelegate.mirrored;
}

class _Part {
  _Part(Map<String, dynamic> data, int index)
    : id = data['candidateId'] as String? ?? 'legacy-$index',
      png = base64Decode(data['png'] as String),
      bounds = Rect.fromLTRB(
        (data['bounds'][0] as num).toDouble(),
        (data['bounds'][1] as num).toDouble(),
        (data['bounds'][2] as num).toDouble(),
        (data['bounds'][3] as num).toDouble(),
      ) {
    if (data['detection'] case {'label': final String label}
        when data['name'] is String &&
            productCategories.contains(data['category'])) {
      detectedClass = label;
      name = data['name'] as String;
      category = data['category'] as String;
      included = true;
    }
  }

  final String id;
  Uint8List png;
  Rect bounds;
  String? detectedClass;
  String? name;
  String? category;
  bool included = false;
}

class _PartsPage extends StatefulWidget {
  const _PartsPage({
    required this.source,
    required this.event,
    required this.store,
  });
  final Uint8List source;
  final String event;
  final DeliveryStore store;

  @override
  State<_PartsPage> createState() => _PartsPageState();
}

class _PartsPageState extends State<_PartsPage> {
  static const _burgundy = Color(0xff761529);
  static const _line = Color(0xffe2d8cb);
  static const _badgeColors = [
    _burgundy,
    Color(0xffa87528),
    Color(0xff3b6141),
    Color(0xff515a83),
  ];

  List<_Part> _parts = [];
  Uint8List? _analysisPreview;
  bool _loading = false;
  String? _error;
  double _aspect = 1.55;
  bool _drawing = false;
  int? _refine;
  Offset? _start;
  Rect? _box;

  @override
  void initState() {
    super.initState();
    _loadAspect();
    _extract();
  }

  Future<void> _loadAspect() async {
    try {
      final codec = await ui.instantiateImageCodec(
        widget.source,
        targetWidth: 320,
      );
      try {
        final image = (await codec.getNextFrame()).image;
        final aspect = image.width / image.height;
        image.dispose();
        if (mounted && _analysisPreview == null) {
          setState(() => _aspect = aspect);
        }
      } finally {
        codec.dispose();
      }
    } on Exception {
      if (mounted) setState(() => _error = 'Fotoğraf açılamadı.');
    }
  }

  Future<void> _extract({Rect? box}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final client = http.Client();
    try {
      final base = parseRoomAnalysisUrl(
        const String.fromEnvironment('ROOM_ANALYSIS_URL'),
      );
      if (base == null) {
        throw const FormatException('Yerel analiz servisi adresi eksik.');
      }
      final isPng = widget.source.first == 137;
      final request = http.MultipartRequest(
        'POST',
        base.resolve('/extract-parts'),
      );
      // Multipart dosya biçimi sunucunun JPEG/PNG doğrulamasıyla aynı olmalı.
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          widget.source,
          filename: isPng ? 'organization.png' : 'organization.jpg',
          contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
        ),
      );
      if (box != null) {
        request.fields['box'] = jsonEncode([
          box.left,
          box.top,
          box.right,
          box.bottom,
        ]);
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(minutes: 3));
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw FormatException(
          data['detail'] is String
              ? data['detail'] as String
              : 'SAM kesiti hazırlanamadı.',
        );
      }
      final rows = (data['candidates'] as List).cast<Map<String, dynamic>>();
      final results = [
        for (final (index, row) in rows.indexed) _Part(row, index),
      ];
      final preview = data['previewJpeg'];
      final size = data['analysisSize'];
      if (!mounted) return;
      setState(() {
        if (box == null &&
            preview is String &&
            size is List &&
            size.length == 2) {
          // Servis kutuları EXIF sonrası fotoğrafın koordinatlarındadır.
          _analysisPreview = base64Decode(preview);
          _aspect = (size[0] as num) / (size[1] as num);
        }
        if (results.isEmpty) {
          _error = 'Uygun kesit bulunamadı. Parça Ekle ile seçim yapabilir veya fotoğrafı değiştirebilirsin.';
        } else if (box == null) {
          _parts = results;
        } else if (_refine case final index?) {
          _parts[index]
            ..png = results.first.png
            ..bounds = results.first.bounds;
        } else {
          final part = results.first;
          if (_parts.any(
            (other) => other.id == part.id && other.bounds == part.bounds,
          )) {
            _error = 'Bu kesit zaten listede.';
          } else {
            _parts.add(part);
          }
        }
        _drawing = false;
        _refine = null;
        _box = null;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is FormatException
              ? error.message
              : 'Mac’teki SAM servisine ulaşılamadı.',
        );
      }
    } finally {
      client.close();
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve() async {
    final selected = _parts
        .where((part) => part.included && part.category != null)
        .toList();
    for (final part in selected) {
      if (!mounted) return;
      final saved = await Navigator.of(context).push<List<CatalogProduct>>(
        MaterialPageRoute(
          builder: (_) => ProductInfoPage(
            png: part.png,
            event: widget.event,
            category: part.category!,
            suggestedName: part.name,
            store: widget.store,
          ),
        ),
      );
      if (!mounted || saved == null) return;
      setState(() => part.included = false);
    }
    if (mounted && _parts.every((part) => !part.included)) {
      Navigator.pop(context);
    }
  }

  Widget _badge(int index) => DecoratedBox(
    decoration: BoxDecoration(
      color: _badgeColors[index % _badgeColors.length],
      borderRadius: BorderRadius.circular(5),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Text(
        '${index + 1}',
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'serif',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    ),
  );

  Widget _candidateCard(int index, _Part part) => Padding(
    key: ValueKey(part.id),
    padding: const EdgeInsets.only(bottom: 7),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xfffaf4eb),
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 5, 2, 5),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              height: 52,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: ColoredBox(
                      color: const Color(0xffeee3d6),
                      child: Image.memory(part.png, fit: BoxFit.contain),
                    ),
                  ),
                  Align(alignment: Alignment.topLeft, child: _badge(index)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Text(
                part.detectedClass == null
                    ? part.category ?? 'Kategori seç'
                    : part.name!,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kategori', style: TextStyle(fontSize: 10)),
                  DropdownButtonFormField<String>(
                    key: ValueKey('${part.id}-category'),
                    initialValue: part.category,
                    hint: const Text(
                      'Kategori seç',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff302721),
                    ),
                    isDense: true,
                    isExpanded: true,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 5,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    items: [
                      for (final name in productCategories)
                        DropdownMenuItem(value: name, child: Text(name)),
                    ],
                    onChanged: _loading || _drawing
                        ? null
                        : (value) => setState(() => part.category = value),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            OutlinedButton(
              onPressed: _loading
                  ? null
                  : () => setState(() {
                      _drawing = true;
                      _refine = index;
                      _box = part.bounds;
                    }),
              style: OutlinedButton.styleFrom(
                foregroundColor: _burgundy,
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                side: const BorderSide(color: _burgundy),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text('Düzenle', style: TextStyle(fontSize: 11)),
            ),
            Checkbox(
              semanticLabel: '${index + 1} numaralı parçayı seç',
              value: part.included,
              activeColor: _burgundy,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: _loading || part.category == null
                  ? null
                  : (value) => setState(() => part.included = value ?? false),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => DeliveryPage(
    title: 'Bulunan Parçalar',
    subtitle:
        'Aynı sahnede bulunan parçaları kontrol et ve uygun olanları seç.',
    children: [
      AspectRatio(
        aspectRatio: _aspect,
        child: LayoutBuilder(
          builder: (context, limits) {
            final size = limits.biggest;
            Offset normalized(Offset p) => Offset(
              (p.dx / size.width).clamp(0, 1),
              (p.dy / size.height).clamp(0, 1),
            );
            Rect screen(Rect r) => Rect.fromLTRB(
              r.left * size.width,
              r.top * size.height,
              r.right * size.width,
              r.bottom * size.height,
            );
            return GestureDetector(
              onPanStart: !_drawing || _loading
                  ? null
                  : (e) => _start = normalized(e.localPosition),
              onPanUpdate: !_drawing || _loading
                  ? null
                  : (e) {
                      if (_start case final start?) {
                        setState(
                          () => _box = Rect.fromPoints(
                            start,
                            normalized(e.localPosition),
                          ),
                        );
                      }
                    },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      _analysisPreview ?? widget.source,
                      fit: BoxFit.fill,
                      cacheWidth: 1000,
                    ),
                  ),
                  for (final (index, part) in _parts.indexed)
                    if (!_drawing)
                      Positioned.fromRect(
                        rect: screen(part.bounds),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _badgeColors[index % _badgeColors.length]
                                  .withValues(alpha: part.included ? 1 : .55),
                              width: 2,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: _badge(index),
                          ),
                        ),
                      ),
                  if (_box case final box?)
                    Positioned.fromRect(
                      rect: screen(box),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      if (_loading) const LinearProgressIndicator(),
      if (_error case final error?)
        Padding(padding: const EdgeInsets.all(8), child: Text(error)),
      if (_drawing) ...[
        const Text('Parçanın iki köşesi arasında sürükle.'),
        FilledButton(
          onPressed:
              _loading || (_box?.width ?? 0) < .02 || (_box?.height ?? 0) < .02
              ? null
              : () => _extract(box: _box),
          child: const Text('SAM ile Kesiti Bul'),
        ),
      ] else ...[
        for (final (index, part) in _parts.indexed) _candidateCard(index, part),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _loading
                    ? null
                    : () => setState(() {
                        _drawing = true;
                        _refine = null;
                        _box = null;
                      }),
                icon: const Icon(Icons.add),
                label: const Text('Parça Ekle'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Adayları Yeniden Bul',
              onPressed: _loading ? null : _extract,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const Text('Eksik veya örtülü bölgeleri kontrol et.'),
        FilledButton(
          onPressed:
              _loading || !_parts.any((p) => p.included && p.category != null)
              ? null
              : _approve,
          child: const Text('Seçilenleri Onayla'),
        ),
      ],
    ],
  );
}

class ProductInfoPage extends StatefulWidget {
  const ProductInfoPage({
    required this.png,
    required this.event,
    required this.category,
    required this.store,
    this.suggestedName,
    this.product,
    super.key,
  });
  final Uint8List png;
  final String event;
  final String category;
  final String? suggestedName;
  final DeliveryStore store;
  final CatalogProduct? product;

  @override
  State<ProductInfoPage> createState() => _ProductInfoPageState();
}

class _ProductInfoPageState extends State<ProductInfoPage> {
  static const _cream = Color(0xfffaf4ec);
  static const _burgundy = Color(0xff75192c);
  static const _gold = Color(0xffa8752b);
  static const _ink = Color(0xff2c2520);
  static const _line = Color(0xffdcd0c4);

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.product?.name ?? widget.suggestedName,
  );
  late final _width = TextEditingController(
    text: widget.product?.width?.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: widget.product?.height?.toString() ?? '',
  );
  late final _price = TextEditingController(
    text: widget.product == null
        ? ''
        : (widget.product!.price / 100).toStringAsFixed(2),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  bool _saving = false;
  late String _category = widget.category;
  late final _colors = (widget.product?.colors ?? const <String>[]).toSet();
  late bool _available = widget.product?.available ?? true;

  double? _measure(String text) {
    final number = double.tryParse(text.trim().replaceAll(',', '.'));
    return number != null && number.isFinite && number > 0 ? number : null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final invalidFields = _form.currentState!.validateGranularly();
    if (invalidFields.isNotEmpty) {
      final field = invalidFields.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (field.mounted) Scrollable.ensureVisible(field.context);
      });
      return;
    }
    final name = _name.text.trim();
    final category = _category;
    final width = _measure(_width.text);
    final height = _measure(_height.text);
    final price = priceFromText(_price.text)!;
    final stock = int.parse(_stock.text.trim());
    final colors = _colors.toList();
    final available = _available;
    setState(() => _saving = true);
    try {
      final aspect = widget.product?.aspectRatio ?? await _readCutoutAspect();
      final saved = await widget.store.saveProducts([
        CatalogProduct(
          id: widget.product?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          event: widget.event,
          category: category,
          png: widget.png,
          aspectRatio: aspect,
          price: price,
          width: width,
          height: height,
          stock: stock,
          colors: colors,
          available: available,
        ),
      ]);
      if (mounted) Navigator.pop(context, saved);
    } catch (_) {
      if (mounted) showDeliveryMessage(context, 'Ürün kaydedilemedi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<double> _readCutoutAspect() async {
    final codec = await ui.instantiateImageCodec(widget.png);
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        return image.width / image.height;
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  @override
  void dispose() {
    for (final controller in [_name, _width, _height, _price, _stock]) {
      controller.dispose();
    }
    super.dispose();
  }

  TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
    color: color,
    fontFamily: 'serif',
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.1,
  );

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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limits) {
            final width = limits.maxWidth.clamp(0.0, 560.0);
            final s = width / 900;
            return Center(
              child: SizedBox(
                width: width,
                height: limits.maxHeight,
                child: Form(
                  key: _form,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(41 * s, 0, 41 * s, 32 * s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(s),
                        SizedBox(
                          height: 480 * s,
                          child: Image.memory(
                            widget.png,
                            fit: BoxFit.contain,
                            semanticLabel: 'Ürün kesiti',
                          ),
                        ),
                        SizedBox(height: 22 * s),
                        _identityFields(s),
                        SizedBox(height: 24 * s),
                        _details(s),
                        SizedBox(height: 28 * s),
                        Text('Renk Varyantları', style: _serif(35 * s)),
                        SizedBox(height: 12 * s),
                        _colorOptions(s),
                        SizedBox(height: 20 * s),
                        _availability(s),
                        SizedBox(height: 30 * s),
                        FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: Icon(
                            widget.product == null ? Icons.add : Icons.check,
                            size: 45 * s,
                          ),
                          label: Text(
                            _saving
                                ? 'Kaydediliyor…'
                                : widget.product == null
                                ? 'Kataloğa Ekle'
                                : 'Değişiklikleri Kaydet',
                            style: _serif(34 * s, color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: _burgundy,
                            foregroundColor: Colors.white,
                            minimumSize: Size(0, 80 * s),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(19 * s),
                            ),
                          ),
                        ),
                      ],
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

  Widget _header(double s) => Column(
    children: [
      Text('DEKORA', style: _serif(60 * s).copyWith(letterSpacing: 2 * s)),
      SizedBox(
        width: 525 * s,
        height: 13 * s,
        child: const CustomPaint(painter: _ProductBrandFlourish()),
      ),
      Text(
        'ETKİNLİK DEKORASYONU',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _burgundy,
          fontSize: 16 * s,
          letterSpacing: 4.8 * s,
        ),
      ),
      SizedBox(height: 25 * s),
      Row(
        children: [
          IconButton(
            tooltip: 'Geri',
            onPressed: _saving ? null : () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back, color: _burgundy, size: 42 * s),
          ),
          SizedBox(width: 31 * s),
          Expanded(child: Text('Ürün Bilgileri', style: _serif(43 * s))),
        ],
      ),
    ],
  );

  Widget _identityFields(double s) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextFormField(
        controller: _name,
        enabled: !_saving,
        maxLength: 80,
        style: _serif(54 * s),
        decoration: InputDecoration(
          labelText: 'Ürün adı',
          labelStyle: TextStyle(color: _burgundy, fontSize: 26 * s),
          suffixIcon: Icon(Icons.edit_outlined, color: _burgundy, size: 29 * s),
          isDense: true,
          counterText: '',
          contentPadding: EdgeInsets.only(bottom: 7 * s),
          border: InputBorder.none,
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: _burgundy),
          ),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Ürün adı gir.' : null,
      ),
      SizedBox(height: 5 * s),
      SizedBox(
        width: 284 * s,
        child: DropdownButtonFormField<String>(
          initialValue: _category,
          isExpanded: true,
          isDense: true,
          dropdownColor: _cream,
          borderRadius: BorderRadius.circular(16 * s),
          style: TextStyle(
            color: _ink,
            fontSize: 28 * s,
            fontWeight: FontWeight.w600,
          ),
          icon: Icon(Icons.keyboard_arrow_down, size: 35 * s, color: _ink),
          decoration: InputDecoration(
            labelText: 'Kategori',
            labelStyle: TextStyle(color: _ink, fontSize: 23 * s),
            filled: true,
            fillColor: const Color(0xffeedba6),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20 * s,
              vertical: 12 * s,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25 * s),
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            for (final category in productCategories)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: _saving
              ? null
              : (value) {
                  if (value != null) setState(() => _category = value);
                },
        ),
      ),
    ],
  );

  Widget _details(double s) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(21 * s),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 26 * s, vertical: 7 * s),
      child: Column(
        children: [
          _numberRow(
            s,
            icon: Icons.swap_horiz,
            label: 'Genişlik',
            unit: 'cm',
            controller: _width,
            validator: (value) => _validateMeasure(value),
          ),
          _detailDivider(s),
          _numberRow(
            s,
            icon: Icons.swap_vert,
            label: 'Yükseklik',
            unit: 'cm',
            controller: _height,
            validator: (value) => _validateMeasure(value),
          ),
          _detailDivider(s),
          _numberRow(
            s,
            icon: Icons.payments_outlined,
            label: 'Birim kiralama',
            unit: 'TL',
            controller: _price,
            accent: true,
            validator: (value) => priceFromText(value ?? '') == null
                ? 'Geçerli bir fiyat gir.'
                : null,
          ),
          _detailDivider(s),
          _numberRow(
            s,
            icon: Icons.inventory_2_outlined,
            label: 'Stok adedi',
            controller: _stock,
            integer: true,
            validator: (value) {
              final stock = int.tryParse(value?.trim() ?? '');
              return stock == null || stock < 0 || stock > 999
                  ? '0–999 arasında stok gir.'
                  : null;
            },
          ),
        ],
      ),
    ),
  );

  String? _validateMeasure(String? value) =>
      value != null && value.trim().isNotEmpty && _measure(value) == null
      ? 'Geçerli bir ölçü gir.'
      : null;

  Widget _detailDivider(double s) => Padding(
    padding: EdgeInsets.only(left: 84 * s),
    child: const Divider(color: _line, height: 1),
  );

  Widget _numberRow(
    double s, {
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    String? unit,
    bool accent = false,
    bool integer = false,
  }) {
    final valueStyle = TextStyle(
      color: accent ? _burgundy : _ink,
      fontSize: 29 * s,
      fontWeight: FontWeight.w700,
    );
    return Row(
      children: [
        Icon(icon, color: _gold, size: 40 * s),
        SizedBox(width: 33 * s),
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: TextStyle(color: _ink, fontSize: 28 * s),
          ),
        ),
        Expanded(
          flex: 4,
          child: Semantics(
            label: unit == null ? label : '$label ($unit)',
            child: TextFormField(
              controller: controller,
              enabled: !_saving,
              keyboardType: TextInputType.numberWithOptions(decimal: !integer),
              style: valueStyle,
              textAlign: TextAlign.end,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Gir',
                hintStyle: valueStyle.copyWith(
                  color: const Color(0xff776e65),
                  fontWeight: FontWeight.normal,
                ),
                errorMaxLines: 3,
                contentPadding: EdgeInsets.symmetric(vertical: 13 * s),
                border: InputBorder.none,
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: _burgundy),
                ),
              ),
              validator: validator,
            ),
          ),
        ),
        if (unit != null) ...[
          SizedBox(width: 9 * s),
          Text(unit, style: valueStyle),
        ],
      ],
    );
  }

  Widget _colorOptions(double s) => LayoutBuilder(
    builder: (context, limits) {
      final spacing = 15 * s;
      return Wrap(
        spacing: spacing,
        runSpacing: 10 * s,
        children: [
          for (final entry in catalogColors.entries)
            SizedBox(
              width: (limits.maxWidth - spacing) / 2,
              child: _colorOption(entry.key, Color(entry.value), s),
            ),
        ],
      );
    },
  );

  Widget _colorOption(String name, Color color, double s) {
    final selected = _colors.contains(name);
    final radius = BorderRadius.circular(20 * s);
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? const Color(0xfff7e9e4) : _cream,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? _burgundy : _line),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: _saving
              ? null
              : () => setState(() {
                  if (selected) {
                    _colors.remove(name);
                  } else {
                    _colors.add(name);
                  }
                }),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 25 * s, vertical: 12 * s),
            child: Row(
              children: [
                Container(
                  width: 51 * s,
                  height: 51 * s,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 31 * s),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(color: _ink, fontSize: 28 * s),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? _burgundy : _gold,
                  size: 37 * s,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _availability(double s) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(20 * s),
    ),
    child: SwitchListTile(
      dense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 25 * s),
      title: Text(
        'Kullanılabilir',
        style: TextStyle(
          color: _ink,
          fontSize: 29 * s,
          fontWeight: FontWeight.w700,
        ),
      ),
      activeTrackColor: _burgundy,
      value: _available,
      onChanged: _saving ? null : (value) => setState(() => _available = value),
    ),
  );
}

class _ProductBrandFlourish extends CustomPainter {
  const _ProductBrandFlourish();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 525, size.height / 13);
    final stroke = Paint()
      ..color = const Color(0xffad8037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final curve = Path()
      ..moveTo(0, 7)
      ..cubicTo(37, 19, 55, -4, 91, 7)
      ..quadraticBezierTo(104, 12, 113, 6);
    canvas.drawPath(curve, stroke);
    canvas.save();
    canvas.translate(525, 0);
    canvas.scale(-1, 1);
    canvas.drawPath(curve, stroke);
    canvas.restore();
    canvas.drawPath(
      Path()
        ..moveTo(258, 6)
        ..lineTo(262.5, 3)
        ..lineTo(267, 6)
        ..lineTo(262.5, 9)
        ..close(),
      Paint()..color = const Color(0xffad8037),
    );
  }

  @override
  bool shouldRepaint(covariant _ProductBrandFlourish oldDelegate) => false;
}
