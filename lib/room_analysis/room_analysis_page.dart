import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../app/customer_bottom_menu.dart';
import 'guided_cutout_dialog.dart';
import 'room_analysis_client.dart';

class RoomAnalysisPage extends StatefulWidget {
  const RoomAnalysisPage({
    required this.analysis,
    this.serviceBase,
    this.onNavigate,
    super.key,
  });

  final RoomAnalysis analysis;
  final Uri? serviceBase;
  final ValueChanged<SuggestionDestination>? onNavigate;

  @override
  State<RoomAnalysisPage> createState() => _RoomAnalysisPageState();
}

class _RoomAnalysisPageState extends State<RoomAnalysisPage> {
  bool _wall = true;
  bool _floor = true;
  bool _objects = true;
  bool _preparingBackground = false;
  late RoomAnalysis _analysis = widget.analysis;

  Future<void> _correctResult() async {
    final base = widget.serviceBase;
    final all = widget.analysis.detections;
    final kept = _analysis.detections.toSet();
    final cutouts = _analysis.cutouts.toList();
    final approved = _analysis.approvedCutouts.map((part) => part.id).toSet();
    var keepCurtain = _analysis.curtain != null;
    Future<void> guide(
      BuildContext context,
      StateSetter update, [
      int? index,
    ]) async {
      if (base == null) return;
      final result = await showDialog<RoomCutout>(
        context: context,
        builder: (_) => GuidedCutoutDialog(
          photo: _analysis.photo,
          aspectRatio: _analysis.size.aspectRatio,
          serviceBase: base,
          analysisId: _analysis.analysisId,
          initialBox: index == null ? null : cutouts[index].bounds,
        ),
      );
      if (!context.mounted || result == null) return;
      final details = await _nameCutout(
        context,
        index == null ? '' : cutouts[index].name,
        index == null ? 'Diğer' : cutouts[index].category,
      );
      if (!context.mounted || details == null) return;
      final named = result.withDetails(details.$1, details.$2);
      update(() {
        if (index == null) {
          if (!cutouts.any((part) => part.id == named.id)) {
            cutouts.add(named);
            approved.add(named.id);
          }
        } else if (!cutouts.asMap().entries.any(
          (entry) => entry.key != index && entry.value.id == result.id,
        )) {
          if (approved.remove(cutouts[index].id)) approved.add(named.id);
          cutouts[index] = named;
        }
      });
    }

    final applied = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Sonucu Düzelt'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Yanlış eşya kutularının işaretini kaldır.'),
              for (final (index, box) in all.indexed)
                CheckboxListTile(
                  title: Text('${index + 1}. ${box.label}'),
                  value: kept.contains(box),
                  onChanged: (value) => update(
                    () => value == true ? kept.add(box) : kept.remove(box),
                  ),
                ),
              if (widget.analysis.curtain != null)
                CheckboxListTile(
                  title: const Text('Otomatik perde'),
                  value: keepCurtain,
                  onChanged: (value) =>
                      update(() => keepCurtain = value == true),
                ),
              for (final (index, part) in cutouts.indexed)
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        secondary: Image.memory(
                          part.png,
                          width: 35,
                          height: 35,
                        ),
                        title: Text(part.name),
                        value: approved.contains(part.id),
                        onChanged: (value) => update(() {
                          if (value == true) {
                            approved.add(part.id);
                          } else {
                            approved.remove(part.id);
                          }
                        }),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Kesiti düzenle',
                      onPressed: () => guide(context, update, index),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Kesiti kaldır',
                      icon: const Icon(Icons.close),
                      onPressed: () => update(() {
                        cutouts.removeAt(index);
                        approved.remove(part.id);
                      }),
                    ),
                  ],
                ),
              if (base == null) const Text(roomAnalysisUrlError),
              OutlinedButton(
                onPressed: base == null || cutouts.length >= 12
                    ? null
                    : () => guide(context, update),
                child: const Text('Parça Ekle'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Uygula'),
            ),
          ],
        ),
      ),
    );
    if (mounted && applied == true) {
      setState(
        () => _analysis = widget.analysis.withDetections(
          all.where(kept.contains).toList(),
          correctedCutouts: cutouts,
          approvedCutouts: approved,
          keepCurtain: keepCurtain,
        ),
      );
    }
  }

  Future<(String, String)?> _nameCutout(
    BuildContext context,
    String initial,
    String initialCategory,
  ) {
    var name = initial;
    var category = initialCategory;
    return showDialog<(String, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Parçayı Adlandır'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: initial,
                autofocus: true,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Parça adı'),
                onChanged: (value) => refresh(() => name = value),
                onFieldSubmitted: (_) {
                  if (name.trim().isNotEmpty) {
                    Navigator.pop(context, (name.trim(), category));
                  }
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final value in const [
                    'Fon Perde',
                    'Çiçek',
                    'Balon',
                    'LED',
                    'Taht',
                    'Diğer',
                  ])
                    DropdownMenuItem(value: value, child: Text(value)),
                ],
                onChanged: (value) =>
                    refresh(() => category = value ?? category),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: name.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, (name.trim(), category)),
              child: const Text('Listeye Ekle'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseBackground() async {
    final route = ModalRoute.of(context);
    if (_preparingBackground || route?.isCurrent != true) return;
    final analysis = _analysis;
    // Onaylanan SAM maskeleri özgün fotoğrafın görünür piksellerine aittir.
    if (_objects || !_wall || !_floor) {
      Navigator.pop(context, RoomDesignBackground(analysis, analysis.photo));
      return;
    }
    setState(() => _preparingBackground = true);
    try {
      Uint8List? preview;
      String? reason;
      try {
        if (analysis.wallMask == null || analysis.floorMask == null) {
          throw const RoomAnalysisException('Duvar veya zemin maskesi eksik.');
        }
        final base = widget.serviceBase;
        if (base == null) {
          throw const RoomAnalysisException(roomAnalysisUrlError);
        }
        if (analysis.approvedCutouts.isEmpty &&
            analysis.detections.length != widget.analysis.detections.length) {
          throw const RoomAnalysisException(
            'Düzeltilen kutularla yerel eşya kaldırma doğrulanamadı.',
          );
        }
        preview = await requestLocalRoomPreview(
          base,
          analysis.analysisId,
          cutouts: analysis.approvedCutouts,
        );
      } on RoomAnalysisException catch (error) {
        reason = error.message;
      }
      if (!mounted || route?.isCurrent != true) return;
      final choice = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            preview == null
                ? 'Eşyalar güvenilir biçimde kaldırılamadı'
                : generatedRoomPreviewLabel,
          ),
          scrollable: true,
          content: preview == null
              ? Text(reason!)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.memory(preview, fit: BoxFit.contain),
                    const SizedBox(height: 8),
                    const Text('Gizli duvar ve zemin yüzeyleri tahminidir.'),
                  ],
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Orijinal Fotoğrafla Devam Et'),
            ),
            if (preview != null)
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Bu Görünümle Tasarla'),
              ),
          ],
        ),
      );
      if (mounted && route?.isCurrent == true && choice != null) {
        Navigator.pop(
          context,
          RoomDesignBackground(
            analysis,
            choice ? preview! : analysis.photo,
            generated: choice,
          ),
        );
      }
    } finally {
      // Önizleme beklerken açılan başka bir rota butonu kilitli bırakmamalı.
      if (mounted) setState(() => _preparingBackground = false);
    }
  }

  static const _cream = Color(0xFFFAF3EA);
  static const _burgundy = Color(0xFF75152C);
  static const _gold = Color(0xFFC29145);
  static const _ink = Color(0xFF493C38);

  @override
  Widget build(BuildContext context) {
    final analysis = _analysis;
    final hasWall = analysis.wallMask?.isNotEmpty == true;
    final hasFloor = analysis.floorMask?.isNotEmpty == true;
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
        bottomNavigationBar: CustomerBottomMenu(
          selected: SuggestionDestination.room,
          onNavigate: widget.onNavigate == null
              ? null
              : (destination) {
                  if (destination != SuggestionDestination.room) {
                    widget.onNavigate!(destination);
                  }
                },
          background: _cream,
          foreground: _burgundy,
          border: const Color(0xFFF1E8DE),
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(0.0, 560.0);
              final s = width / 898;
              final topInset = (MediaQuery.viewPaddingOf(context).top - 57 * s)
                  .clamp(0.0, double.infinity);
              return SingleChildScrollView(
                padding: EdgeInsets.only(top: topInset, bottom: 14 * s),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(context, s),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 45 * s),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mekân Analizi',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 66 * s,
                                  fontWeight: FontWeight.w700,
                                  height: 1.04,
                                  color: _burgundy,
                                ),
                              ),
                              SizedBox(height: 22 * s),
                              Text(
                                'Mekân fotoğrafını analiz ederek duvar, zemin ve eşyaları otomatik olarak belirliyoruz.',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 29 * s,
                                  height: 1.22,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 37 * s),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 48 * s),
                          child: Row(
                            children: [
                              Expanded(
                                child: _LayerToggle(
                                  label: 'Duvar',
                                  active: hasWall && _wall,
                                  color: const Color(0xFFAF6C73),
                                  scale: s,
                                  onPressed: hasWall && !_preparingBackground
                                      ? () => setState(() => _wall = !_wall)
                                      : null,
                                ),
                              ),
                              SizedBox(width: 33 * s),
                              Expanded(
                                child: _LayerToggle(
                                  label: 'Zemin',
                                  active: hasFloor && _floor,
                                  color: const Color(0xFFC9A15C),
                                  scale: s,
                                  onPressed: hasFloor && !_preparingBackground
                                      ? () => setState(() => _floor = !_floor)
                                      : null,
                                ),
                              ),
                              SizedBox(width: 33 * s),
                              Expanded(
                                child: _LayerToggle(
                                  label: 'Eşyalar',
                                  active: _objects,
                                  color: _burgundy,
                                  scale: s,
                                  outline: true,
                                  onPressed: _preparingBackground
                                      ? null
                                      : () => setState(
                                          () => _objects = !_objects,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 33 * s),
                        _analysisPhoto(analysis, s),
                        SizedBox(height: 28 * s),
                        _reviewCard(s, hasWall, hasFloor),
                      ],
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

  Widget _header(BuildContext context, double s) => SizedBox(
    height: 204 * s,
    child: Stack(
      children: [
        Positioned(
          left: 14 * s,
          top: 72 * s,
          width: 88 * s,
          height: 88 * s,
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.arrow_back_rounded,
              size: 49 * s,
              color: _burgundy,
            ),
          ),
        ),
        Positioned(
          top: 32 * s,
          left: 429 * s,
          width: 41 * s,
          height: 42 * s,
          child: const CustomPaint(painter: _AnalysisBrandLeaf()),
        ),
        Positioned(
          top: 79 * s,
          left: 235 * s,
          right: 235 * s,
          height: 63 * s,
          child: Row(
            children: [
              SizedBox(
                width: 66 * s,
                child: Divider(color: _gold, thickness: 1.7 * s),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'DEKORA',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 50 * s,
                      letterSpacing: 5 * s,
                      color: _burgundy,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 66 * s,
                child: Divider(color: _gold, thickness: 1.7 * s),
              ),
            ],
          ),
        ),
        Positioned(
          top: 141 * s,
          left: 180 * s,
          right: 180 * s,
          height: 27 * s,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'ETKİNLİK DEKORASYONU',
              style: TextStyle(
                fontSize: 16 * s,
                letterSpacing: 5.6 * s,
                color: _ink,
              ),
            ),
          ),
        ),
        Positioned(
          top: 88 * s,
          right: 26 * s,
          height: 58 * s,
          child: ExcludeSemantics(
            child: Row(
              children: [
                Icon(
                  Icons.favorite_border_rounded,
                  size: 46 * s,
                  color: _burgundy,
                ),
                SizedBox(width: 29 * s),
                Icon(
                  Icons.notifications_none_rounded,
                  size: 47 * s,
                  color: _burgundy,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _analysisPhoto(RoomAnalysis analysis, double s) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 15 * s),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30 * s),
      child: ColoredBox(
        color: const Color(0xFFF0E4D7),
        child: SizedBox(
          height: 674 * s,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = Offset.zero & constraints.biggest;
              // Fotoğraf, SegFormer maskeleri ve YOLO kutuları aynı EXIF sonrası ölçek ve ofseti kullanır.
              final fitted = applyBoxFit(
                BoxFit.contain,
                analysis.size,
                viewport.size,
              );
              final imageRect = Alignment.center.inscribe(
                fitted.destination,
                viewport,
              );
              final scale = imageRect.width / analysis.size.width;
              final curtain = analysis.curtain;
              final boxes = [
                if (_objects) ...[
                  ...analysis.detections,
                  if (curtain != null)
                    RoomDetection(
                      curtain.detection.label,
                      curtain.detection.bounds.expandToInclude(curtain.bounds),
                    ),
                ],
                // SAM kutuları normalize gelir. YOLO gibi aynı fotoğraf
                // piksellerine çevrilir, sonra aynı ölçekle çizilir.
                if (_objects)
                  for (final part in analysis.approvedCutouts)
                    RoomDetection(
                      part.name,
                      Rect.fromLTRB(
                        part.bounds.left * analysis.size.width,
                        part.bounds.top * analysis.size.height,
                        part.bounds.right * analysis.size.width,
                        part.bounds.bottom * analysis.size.height,
                      ),
                    ),
              ];
              final cacheWidth =
                  (imageRect.width * MediaQuery.devicePixelRatioOf(context))
                      .ceil()
                      .clamp(1, analysis.size.width.toInt());
              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: imageRect,
                    child: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(
                            analysis.photo,
                            fit: BoxFit.fill,
                            cacheWidth: cacheWidth,
                          ),
                          if (_wall && analysis.wallMask?.isNotEmpty == true)
                            _mask(analysis.wallMask!, cacheWidth, 177, 91, 111),
                          if (_floor && analysis.floorMask?.isNotEmpty == true)
                            _mask(
                              analysis.floorMask!,
                              cacheWidth,
                              202,
                              154,
                              70,
                            ),
                          if (_objects)
                            if (curtain != null)
                              Positioned.fromRect(
                                rect: Rect.fromLTWH(
                                  curtain.bounds.left * scale,
                                  curtain.bounds.top * scale,
                                  curtain.bounds.width * scale,
                                  curtain.bounds.height * scale,
                                ),
                                child: Image.memory(
                                  curtain.cutout,
                                  fit: BoxFit.fill,
                                  color: const Color(0x8062DCC4),
                                  colorBlendMode: BlendMode.srcIn,
                                ),
                              ),
                          for (final item in boxes)
                            Positioned.fromRect(
                              rect: Rect.fromLTRB(
                                item.bounds.left * scale,
                                item.bounds.top * scale,
                                item.bounds.right * scale,
                                item.bounds.bottom * scale,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: _cream,
                                    width: 3.3 * s,
                                  ),
                                  borderRadius: BorderRadius.circular(16 * s),
                                ),
                              ),
                            ),
                          for (final item in boxes)
                            Positioned(
                              left: (item.bounds.left * scale + 10 * s).clamp(
                                0.0,
                                imageRect.width,
                              ),
                              top: (item.bounds.top * scale - 22 * s).clamp(
                                0.0,
                                imageRect.height,
                              ),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      (imageRect.width -
                                              item.bounds.left * scale -
                                              10 * s)
                                          .clamp(0.0, imageRect.width),
                                ),
                                decoration: BoxDecoration(
                                  color: _cream,
                                  borderRadius: BorderRadius.circular(15 * s),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14 * s,
                                  vertical: 6 * s,
                                ),
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: TextStyle(
                                    color: _burgundy,
                                    fontSize: 23 * s,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _reviewCard(double s, bool hasWall, bool hasFloor) {
    final details = [
      if (hasWall && hasFloor)
        'Duvar ve zemin ayrıldı.'
      else if (hasWall)
        'Duvar ayrıldı.'
      else if (hasFloor)
        'Zemin ayrıldı.',
      if (_analysis.detections.isEmpty)
        'Eşya bulunamadı.'
      else
        '${_analysis.detections.length} eşya bulundu.',
      if (_analysis.curtain != null)
        'Perde bulundu.'
      else if (_analysis.curtainStatus == 'not_found')
        'Perde bulunamadı.'
      else if (_analysis.curtainStatus == 'unreliable')
        'Perde maskesi güvenilir bulunmadı.'
      else if (_analysis.curtainStatus == 'unavailable')
        'Perde analizi kullanılamadı.',
      if (_analysis.approvedCutouts.isNotEmpty)
        '${_analysis.approvedCutouts.length} onaylı parça hazır.',
    ].join(' ');
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 32 * s),
      padding: EdgeInsets.fromLTRB(31 * s, 22 * s, 31 * s, 20 * s),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFDEBD90), width: 1.8 * s),
        borderRadius: BorderRadius.circular(29 * s),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4 * s),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _gold,
                  ),
                  child: SizedBox.square(
                    dimension: 43 * s,
                    child: Icon(
                      Icons.check_rounded,
                      size: 34 * s,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 21 * s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analizi kontrol et',
                      style: TextStyle(
                        fontFamily: 'serif',
                        color: _burgundy,
                        fontSize: 46 * s,
                        fontWeight: FontWeight.w700,
                        height: 1.06,
                      ),
                    ),
                    SizedBox(height: 7 * s),
                    Text(
                      details,
                      style: TextStyle(color: _ink, fontSize: 28 * s),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 29 * s),
          SizedBox(
            height: 68 * s,
            child: OutlinedButton(
              onPressed: _preparingBackground ? null : _correctResult,
              style: OutlinedButton.styleFrom(
                foregroundColor: _burgundy,
                side: BorderSide(color: _burgundy, width: 1.8 * s),
                padding: EdgeInsets.symmetric(horizontal: 13 * s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25 * s),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Sonucu Düzelt',
                  style: TextStyle(
                    fontSize: 30 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 18 * s),
          SizedBox(
            height: 80 * s,
            child: FilledButton(
              onPressed: _preparingBackground ? null : _chooseBackground,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C1E2D),
                foregroundColor: _cream,
                disabledBackgroundColor: const Color(0xFF945764),
                disabledForegroundColor: _cream,
                padding: EdgeInsets.symmetric(horizontal: 13 * s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25 * s),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _preparingBackground
                          ? 'Arka plan hazırlanıyor…'
                          : 'Bu Mekânla Tasarla',
                      style: TextStyle(
                        fontSize: 35 * s,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 21 * s),
                    Icon(Icons.arrow_forward_rounded, size: 48 * s),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mask(Uint8List bytes, int cacheWidth, double r, double g, double b) {
    // Servisin siyah/beyaz PNG maskesinde siyahı saydam, beyazı renkli göster.
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        0,
        0,
        0,
        0,
        r,
        0,
        0,
        0,
        0,
        g,
        0,
        0,
        0,
        0,
        b,
        0.42,
        0,
        0,
        0,
        0,
      ]),
      child: Image.memory(bytes, fit: BoxFit.fill, cacheWidth: cacheWidth),
    );
  }
}

class _LayerToggle extends StatelessWidget {
  const _LayerToggle({
    required this.label,
    required this.active,
    required this.color,
    required this.scale,
    required this.onPressed,
    this.outline = false,
  });

  final String label;
  final bool active;
  final Color color;
  final double scale;
  final VoidCallback? onPressed;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final corners = BorderRadius.circular(22 * s);
    return Semantics(
      button: true,
      toggled: active,
      child: SizedBox(
        height: 68 * s,
        child: Material(
          type: MaterialType.transparency,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: BorderSide(color: const Color(0xFFDACEC3), width: 1.9 * s),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: corners,
            child: Opacity(
              opacity: onPressed == null ? .5 : 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12 * s),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 46 * s,
                        height: 42 * s,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: active && !outline
                                ? color
                                : Colors.transparent,
                            border: Border.all(
                              color: active
                                  ? color
                                  : color.withValues(alpha: .32),
                              width: 2.6 * s,
                            ),
                            borderRadius: BorderRadius.circular(10 * s),
                          ),
                        ),
                      ),
                      SizedBox(width: 18 * s),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 29 * s,
                          color: _RoomAnalysisPageState._ink,
                          fontWeight: FontWeight.w500,
                        ),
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
  }
}

class _AnalysisBrandLeaf extends CustomPainter {
  const _AnalysisBrandLeaf();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 41, size.height / 42);
    final stroke = Paint()
      ..color = _RoomAnalysisPageState._gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(20.5, 2)
        ..quadraticBezierTo(12, 15, 20.5, 25)
        ..quadraticBezierTo(29, 15, 20.5, 2)
        ..moveTo(3, 16)
        ..quadraticBezierTo(5, 28, 17, 31)
        ..quadraticBezierTo(15, 20, 3, 16)
        ..moveTo(38, 16)
        ..quadraticBezierTo(36, 28, 24, 31)
        ..quadraticBezierTo(26, 20, 38, 16),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(20.5, 32)
        ..lineTo(24, 36)
        ..lineTo(20.5, 40)
        ..lineTo(17, 36)
        ..close(),
      Paint()..color = _RoomAnalysisPageState._gold,
    );
  }

  @override
  bool shouldRepaint(covariant _AnalysisBrandLeaf oldDelegate) => false;
}
