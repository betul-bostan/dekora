import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:image_picker/image_picker.dart';

import '../app/customer_bottom_menu.dart';
import 'room_analysis_client.dart';
import 'room_analysis_page.dart';

class RoomPhotoPage extends StatefulWidget {
  const RoomPhotoPage({
    super.key,
    this.picker,
    this.onNavigate,
    this.serviceUrl = const String.fromEnvironment('ROOM_ANALYSIS_URL'),
  });

  final ImagePicker? picker;
  final ValueChanged<SuggestionDestination>? onNavigate;
  final String serviceUrl;

  @override
  State<RoomPhotoPage> createState() => _RoomPhotoPageState();
}

class _RoomPhotoPageState extends State<RoomPhotoPage> {
  late final _picker = widget.picker ?? ImagePicker();
  Uint8List? _photo;
  bool _isPng = false;
  bool _analyzing = false;
  Future<void>? _selection;
  String? _selectionError;
  String? _analysisError;
  final _width = TextEditingController();
  final _height = TextEditingController();

  double? _measure(String raw) {
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _pickPhoto(recover: true);
    }
  }

  Future<void> _pickPhoto({
    bool recover = false,
    ImageSource source = ImageSource.gallery,
  }) async {
    if (_selection != null) return;
    final selection = _readPhoto(recover: recover, source: source);
    setState(() {
      _selection = selection;
      _selectionError = null;
    });
    try {
      await selection;
    } finally {
      if (mounted) setState(() => _selection = null);
    }
  }

  Future<void> _readPhoto({
    required bool recover,
    required ImageSource source,
  }) async {
    try {
      final XFile? file;
      if (recover) {
        // Android etkinliği yeniden oluşturulursa galeri sonucu burada kalabilir.
        final lost = await _picker.retrieveLostData();
        if (lost.exception case final error?) throw error;
        final files = lost.files;
        file = files != null && files.isNotEmpty ? files.first : lost.file;
      } else {
        file = await _picker.pickImage(
          source: source,
          requestFullMetadata: false,
        );
      }
      if (file == null || !mounted) return;
      if (await file.length() > 20 * 1024 * 1024) {
        throw const RoomAnalysisException('En fazla 20 MiB fotoğraf seç.');
      }
      final bytes = await file.readAsBytes();
      final isPng =
          bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4e &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0d &&
          bytes[5] == 0x0a &&
          bytes[6] == 0x1a &&
          bytes[7] == 0x0a;
      final isJpeg =
          bytes.length >= 3 &&
          bytes[0] == 0xff &&
          bytes[1] == 0xd8 &&
          bytes[2] == 0xff;
      if (!isPng && !isJpeg) {
        throw const RoomAnalysisException('JPEG veya PNG fotoğraf seç.');
      }
      if (!mounted) return;
      setState(() {
        _photo = bytes;
        _isPng = isPng;
        _selectionError = null;
        _analysisError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _selectionError = error is RoomAnalysisException ? error.message : 'Fotoğraf açılamadı. Kamera iznini kontrol et veya galeriden seç.';
      });
    }
  }

  Future<void> _analyze() async {
    final photo = _photo;
    final base = parseRoomAnalysisUrl(widget.serviceUrl);
    if (photo == null || _analyzing || _selection != null || base == null) {
      return;
    }
    final width = _measure(_width.text);
    final height = _measure(_height.text);
    if ((_width.text.trim().isNotEmpty && width == null) ||
        (_height.text.trim().isNotEmpty && height == null)) {
      setState(
        () => _analysisError =
            'Ölçüleri santimetre olarak pozitif sayı gir veya boş bırak.',
      );
      return;
    }
    setState(() {
      _analyzing = true;
      _analysisError = null;
    });
    try {
      final result = await analyzeRoom(photo, isPng: _isPng, base: base);
      await _selection;
      if (!mounted || !identical(photo, _photo)) return;
      final accepted = await Navigator.of(context).push<RoomDesignBackground>(
        MaterialPageRoute<RoomDesignBackground>(
          builder: (_) => RoomAnalysisPage(
            analysis: result,
            serviceBase: base,
            onNavigate: widget.onNavigate,
          ),
        ),
      );
      if (mounted && accepted != null && identical(photo, _photo)) {
        Navigator.of(context).pop(
          RoomDesignBackground(
            accepted.analysis,
            accepted.photo,
            generated: accepted.generated,
            widthCm: width,
            heightCm: height,
          ),
        );
      }
    } catch (error) {
      await _selection;
      if (!mounted || !identical(photo, _photo)) return;
      setState(() {
        _analysisError = error is RoomAnalysisException
            ? error.message
            : 'Servisten geçerli bir analiz sonucu alınamadı. Tekrar dene.';
      });
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  static const _cream = Color(0xFFFAF4EB);
  static const _burgundy = Color(0xFF741B31);
  static const _gold = Color(0xFFBD903E);
  static const _ink = Color(0xFF282828);

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final hasServiceUrl = parseRoomAnalysisUrl(widget.serviceUrl) != null;
    final errorColor = Theme.of(context).colorScheme.error;
    return AnnotatedRegion<SystemUiOverlayStyle>(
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(0.0, 560.0);
              final s = width / 899;
              final topInset = (MediaQuery.viewPaddingOf(context).top - 57 * s)
                  .clamp(0.0, double.infinity);
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.only(top: topInset),
                    sliver: SliverToBoxAdapter(
                      child: Center(
                        child: SizedBox(
                          width: width,
                          child: Column(
                            children: [
                              _header(context, s),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 19 * s,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(41 * s),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 543 * s,
                                    child: ColoredBox(
                                      color: const Color(0xFFF1E8DA),
                                      // Örnek salon yalnız ekranda çizilir. Analiz her zaman _photo kullanır.
                                      child: photo == null
                                          ? Image.asset(
                                              'assets/room_photo/sample_living_room.png',
                                              fit: BoxFit.cover,
                                              semanticLabel:
                                                  'Örnek salon fotoğrafı',
                                            )
                                          : Image.memory(
                                              photo,
                                              fit: BoxFit.contain,
                                              cacheWidth: 1080,
                                              errorBuilder: (_, _, _) =>
                                                  const Center(
                                                    child: Text(
                                                      'Önizleme açılamadı.',
                                                    ),
                                                  ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 38 * s),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 29 * s,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _pickButton(
                                        s,
                                        icon: Icons.photo_outlined,
                                        label: 'Galeriden Seç',
                                        onPressed: _selection == null
                                            ? _pickPhoto
                                            : null,
                                      ),
                                    ),
                                    SizedBox(width: 19 * s),
                                    Expanded(
                                      child: _pickButton(
                                        s,
                                        icon: Icons.camera_alt_outlined,
                                        label: 'Fotoğraf Çek',
                                        onPressed: _selection == null
                                            ? () => _pickPhoto(
                                                source: ImageSource.camera,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_selectionError case final message?)
                                _message(message, s, errorColor)
                              else if (_selection != null)
                                _message(
                                  'Fotoğraf seçimi bekleniyor…',
                                  s,
                                  _ink,
                                ),
                              if (!hasServiceUrl)
                                _message(roomAnalysisUrlError, s, errorColor),
                              SizedBox(height: 50 * s),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 39 * s,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _measureField(
                                        _width,
                                        'Alan Genişliği',
                                        '300',
                                        s,
                                      ),
                                    ),
                                    SizedBox(width: 42 * s),
                                    Expanded(
                                      child: _measureField(
                                        _height,
                                        'Alan Yüksekliği',
                                        '240',
                                        s,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: width,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 39 * s),
                              if (_analysisError case final message?)
                                _message(message, s, errorColor),
                              _info(s),
                              SizedBox(height: 38 * s),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 29 * s,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 103 * s,
                                  child: FilledButton(
                                    onPressed:
                                        photo != null &&
                                            hasServiceUrl &&
                                            !_analyzing &&
                                            _selection == null
                                        ? _analyze
                                        : null,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _burgundy,
                                      foregroundColor: _cream,
                                      disabledBackgroundColor: const Color(
                                        0xFF89515E,
                                      ),
                                      disabledForegroundColor: _cream,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12 * s,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          25 * s,
                                        ),
                                      ),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        children: [
                                          Text(
                                            _analyzing
                                                ? 'Mekân analiz ediliyor…'
                                                : _analysisError != null
                                                ? 'Tekrar Dene'
                                                : 'Mekânı Analiz Et',
                                            style: TextStyle(
                                              fontFamily: 'serif',
                                              fontWeight: FontWeight.w700,
                                              fontSize: 41 * s,
                                            ),
                                          ),
                                          SizedBox(width: 26 * s),
                                          if (_analyzing)
                                            SizedBox.square(
                                              dimension: 30 * s,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: _cream,
                                              ),
                                            )
                                          else
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 48 * s,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double s) => SizedBox(
    height: 476 * s,
    child: Stack(
      children: [
        Positioned(
          left: 18 * s,
          top: 86 * s,
          width: 91 * s,
          height: 91 * s,
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            padding: EdgeInsets.zero,
            color: _burgundy,
            icon: Icon(Icons.arrow_back_rounded, size: 52 * s),
          ),
        ),
        Positioned(
          left: 413 * s,
          top: 39 * s,
          width: 70 * s,
          height: 42 * s,
          child: const CustomPaint(painter: _RoomBrandLeaf()),
        ),
        Positioned(
          top: 82 * s,
          left: 217 * s,
          right: 217 * s,
          height: 73 * s,
          child: Row(
            children: [
              SizedBox(
                width: 71 * s,
                child: Divider(color: _gold, thickness: 2 * s),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'DEKORA',
                    style: TextStyle(
                      color: _burgundy,
                      fontFamily: 'serif',
                      fontSize: 63 * s,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 4 * s,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 71 * s,
                child: Divider(color: _gold, thickness: 2 * s),
              ),
            ],
          ),
        ),
        _headerText(
          'ETKİNLİK DEKORASYONU',
          top: 155,
          height: 28,
          s: s,
          style: TextStyle(color: _ink, fontSize: 18 * s, letterSpacing: 6 * s),
        ),
        _headerText(
          'Mekânını Ekle',
          top: 222,
          height: 103,
          s: s,
          style: TextStyle(
            color: _burgundy,
            fontFamily: 'serif',
            fontSize: 78 * s,
            fontWeight: FontWeight.w700,
          ),
        ),
        Positioned(
          left: 365 * s,
          top: 346 * s,
          width: 170 * s,
          height: 4 * s,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ),
        _headerText(
          'Dekoru yerleştireceğin alanı seç.',
          top: 371,
          height: 56,
          s: s,
          style: TextStyle(color: _ink, fontSize: 38 * s),
        ),
      ],
    ),
  );

  Widget _headerText(
    String text, {
    required double top,
    required double height,
    required double s,
    required TextStyle style,
  }) => Positioned(
    left: 42 * s,
    right: 42 * s,
    top: top * s,
    height: height * s,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: style),
    ),
  );

  Widget _pickButton(
    double s, {
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) => SizedBox(
    height: 92 * s,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: _burgundy,
        padding: EdgeInsets.symmetric(horizontal: 12 * s),
        side: BorderSide(color: _burgundy, width: 1.8 * s),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22 * s),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Icon(icon, size: 57 * s),
            SizedBox(width: 25 * s),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 34 * s,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _measureField(
    TextEditingController controller,
    String label,
    String hint,
    double s,
  ) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(21 * s),
      borderSide: BorderSide(color: const Color(0xFFCBBBA4), width: 2 * s),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _ink,
            fontSize: 31 * s,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 9 * s),
        Semantics(
          label: '$label, santimetre',
          child: SizedBox(
            height: 91 * s,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                color: _ink,
                fontSize: 39 * s,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(
                  color: const Color(0xFF77716B),
                  fontSize: 39 * s,
                ),
                contentPadding: EdgeInsets.only(
                  left: 42 * s,
                  top: 23 * s,
                  bottom: 23 * s,
                ),
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(color: _burgundy, width: 2 * s),
                ),
                suffixIconConstraints: BoxConstraints(maxWidth: 105 * s),
                suffixIcon: Padding(
                  padding: EdgeInsets.only(right: 20 * s),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 40 * s,
                          width: 2 * s,
                          child: const ColoredBox(color: Color(0xFFE8DAC7)),
                        ),
                        SizedBox(width: 22 * s),
                        Text(
                          'cm',
                          style: TextStyle(color: _ink, fontSize: 30 * s),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _info(double s) => Container(
    margin: EdgeInsets.symmetric(horizontal: 32 * s),
    padding: EdgeInsets.symmetric(horizontal: 24 * s, vertical: 17 * s),
    decoration: BoxDecoration(
      color: const Color(0xFFF7EDDF),
      borderRadius: BorderRadius.circular(26 * s),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: _gold, size: 53 * s),
        SizedBox(width: 24 * s),
        Expanded(
          child: Text(
            'Ölçüleri kendin gir. Fotoğraftan kesin ölçü hesaplanmaz.',
            style: TextStyle(color: _ink, fontSize: 30 * s, height: 1.15),
          ),
        ),
      ],
    ),
  );

  Widget _message(String message, double s, Color color) => Padding(
    padding: EdgeInsets.fromLTRB(29 * s, 14 * s, 29 * s, 0),
    child: Text(message, style: TextStyle(color: color)),
  );
}

class _RoomBrandLeaf extends CustomPainter {
  const _RoomBrandLeaf();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 70, size.height / 42);
    final stroke = Paint()
      ..color = _RoomPhotoPageState._gold
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(2, 19)
        ..cubicTo(24, 16, 35, 26, 68, 12)
        ..moveTo(11, 19)
        ..cubicTo(6, 12, 9, 7, 10, 5)
        ..cubicTo(17, 8, 20, 14, 11, 19)
        ..moveTo(29, 20)
        ..cubicTo(27, 11, 32, 6, 39, 2)
        ..cubicTo(41, 11, 37, 16, 29, 20)
        ..moveTo(45, 19)
        ..cubicTo(49, 10, 56, 6, 67, 6)
        ..cubicTo(63, 15, 55, 21, 45, 19)
        ..moveTo(10, 19)
        ..cubicTo(17, 19, 23, 26, 21, 33)
        ..cubicTo(14, 32, 9, 25, 10, 19)
        ..moveTo(28, 21)
        ..cubicTo(36, 22, 44, 31, 44, 39)
        ..cubicTo(36, 38, 28, 32, 28, 21)
        ..moveTo(47, 21)
        ..cubicTo(57, 18, 64, 23, 68, 29)
        ..cubicTo(58, 32, 51, 27, 47, 21),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RoomBrandLeaf oldDelegate) => false;
}
