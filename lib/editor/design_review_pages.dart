import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/customer_bottom_menu.dart';
import '../app/delivery_layout.dart';
import '../app/delivery_store.dart';
import '../room_analysis/cutout_alpha.dart';
import '../room_analysis/room_analysis_client.dart';
import 'catalog_product.dart';
import 'decor_item.dart';
import 'design_store.dart';
import 'editor_controller.dart';
import 'room_preview.dart';
import 'organizer_color_mask.dart';
import 'regional_decor_color.dart';

export '../app/customer_bottom_menu.dart' show SuggestionDestination;

int knownTotal(Map<DecorItem, DecorPlacement> items) => items.entries.fold(
  0,
  (total, row) => total + (row.key.unitPrice ?? 0) * row.value.quantity,
);

bool hasUnknownPrice(Map<DecorItem, DecorPlacement> items) =>
    items.keys.any((item) => item.unitPrice == null);

class DecorColorPage extends StatefulWidget {
  const DecorColorPage({
    required this.item,
    required this.placement,
    required this.placements,
    required this.layerOrder,
    required this.background,
    this.curtainTint,
    super.key,
  });

  final DecorItem? item;
  final DecorPlacement? placement;
  final Map<DecorItem, DecorPlacement> placements;
  final List<DecorItem> layerOrder;
  final RoomDesignBackground? background;
  final int? curtainTint;

  @override
  State<DecorColorPage> createState() => _DecorColorPageState();
}

class _DecorColorPageState extends State<DecorColorPage> {
  static const _cream = Color(0xfff9f3eb);
  static const _burgundy = Color(0xff74172a);
  static const _gold = Color(0xffc69955);
  static const _ink = Color(0xff303031);
  static const _palette = ['Siyah', 'Bordo', 'Krem', 'Pembe'];

  late int? _tint = widget.item == null
      ? widget.curtainTint
      : widget.placement?.tint;
  late double _opacity = widget.placement?.opacity ?? 1;
  late final _preview = EditorController()
    ..openDesign(widget.placements, widget.layerOrder);

  bool? _validSamMask;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null && item.product != null) {
      OrganizerColorMask.load(item).then((mask) {
        if (mounted) setState(() => _validSamMask = mask != null);
      });
    } else if (item?.cutoutPng case final png?) {
      CutoutAlpha.load(png).then((mask) {
        if (mounted) setState(() => _validSamMask = mask != null);
      });
    }
  }

  bool get _canRecolor {
    final item = widget.item;
    if (item == null) return true;
    if (item.cutoutPng != null || item.product != null) {
      return _validSamMask == true;
    }
    return supportsDecorColor(item);
  }

  void _update(int? tint, double opacity) {
    setState(() {
      _tint = tint;
      _opacity = opacity;
      if (widget.item case final item?) {
        _preview.personalize(item, tint: tint, opacity: opacity);
      }
    });
  }

  Future<void> _editOpacity() async {
    final opacity = await showDialog<double>(
      context: context,
      builder: (context) {
        var pending = _opacity;
        return StatefulBuilder(
          builder: (context, refresh) => AlertDialog(
            title: Text('Şeffaflık · %${(pending * 100).round()}'),
            content: Slider(
              value: pending,
              activeColor: _burgundy,
              onChanged: (value) => refresh(() => pending = value),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, pending),
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
      },
    );
    if (mounted && opacity != null) _update(_tint, opacity);
  }

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background = widget.background;
    final offeredColors = widget.item?.product?.colors ?? const <String>[];
    final colors = offeredColors.isEmpty
        ? _palette
        : [
            ..._palette.where(offeredColors.contains),
            ...offeredColors.where((name) => !_palette.contains(name)),
          ];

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
          child: LayoutBuilder(
            builder: (context, limits) {
              final width = limits.maxWidth.clamp(0.0, 540.0);
              final scale = width / 899;
              return SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 26 * scale),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(scale),
                          SizedBox(height: 31 * scale),
                          Padding(
                            padding: EdgeInsets.only(left: 10 * scale),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rengini Değiştir',
                                  style: _serif(60 * scale),
                                ),
                                SizedBox(height: 16 * scale),
                                SizedBox(
                                  width: 134 * scale,
                                  child: Divider(
                                    height: 5 * scale,
                                    thickness: 5 * scale,
                                    color: _gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 35 * scale),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(34 * scale),
                            child: AspectRatio(
                              aspectRatio: 828 / 540,
                              child: IgnorePointer(
                                child: RoomPreview(
                                  controller: _preview,
                                  roomPhoto: background?.photo,
                                  roomAnalysis: background?.analysis,
                                  curtainTint: widget.item == null
                                      ? _tint
                                      : widget.curtainTint,
                                  roomPhotoLabel: background?.generated == true
                                      ? generatedRoomPreviewLabel
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 26 * scale),
                          _productCard(scale),
                          SizedBox(height: 24 * scale),
                          Wrap(
                            alignment: WrapAlignment.center,
                            runSpacing: 12 * scale,
                            children: [
                              for (final name in colors)
                                SizedBox(
                                  width: 199 * scale,
                                  child: _swatch(name, scale),
                                ),
                            ],
                          ),
                          SizedBox(height: 34 * scale),
                          _approvalNote(scale),
                          SizedBox(height: 35 * scale),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: _burgundy,
                              foregroundColor: Colors.white,
                              minimumSize: Size(0, 86 * scale),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24 * scale),
                              ),
                              textStyle: TextStyle(
                                fontSize: 35 * scale,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed:
                                widget.item?.cutoutPng != null && !_canRecolor
                                ? null
                                : () => Navigator.pop(context, (
                                    tint: _tint,
                                    opacity: _opacity,
                                  )),
                            child: const Text('Rengi Uygula'),
                          ),
                          SizedBox(height: 18 * scale),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _burgundy,
                              minimumSize: Size(0, 80 * scale),
                              side: BorderSide(
                                color: _burgundy,
                                width: 2 * scale,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22 * scale),
                              ),
                              textStyle: TextStyle(
                                fontSize: 34 * scale,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Vazgeç'),
                          ),
                          SizedBox(height: 23 * scale),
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
  }

  TextStyle _serif(double size) => TextStyle(
    fontFamily: 'serif',
    fontWeight: FontWeight.w700,
    fontSize: size,
    color: _burgundy,
    height: 1.1,
  );

  Widget _header(double s) => SizedBox(
    height: 130 * s,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: Image.asset(
            'assets/editor/color_screen_lotus.png',
            height: 52 * s,
            excludeFromSemantics: true,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: 20 * s),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 69 * s,
                  child: Divider(color: _gold),
                ),
                SizedBox(width: 23 * s),
                Text(
                  'DEKORA',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 58 * s,
                    letterSpacing: 4 * s,
                    color: _burgundy,
                    height: 1,
                  ),
                ),
                SizedBox(width: 23 * s),
                SizedBox(
                  width: 69 * s,
                  child: Divider(color: _gold),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: IconButton(
            onPressed: () => Navigator.maybePop(context),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(Icons.arrow_back, color: _burgundy, size: 48 * s),
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: EdgeInsets.only(right: 8 * s, bottom: 17 * s),
            child: ExcludeSemantics(
              child: Icon(
                Icons.favorite_border,
                color: _burgundy,
                size: 54 * s,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _productCard(double s) {
    final item = widget.item;
    final thumbnail = item == null
        ? Image.memory(
            widget.background!.analysis.curtain!.cutout,
            fit: BoxFit.contain,
          )
        : DecorArt(item: item, tint: _tint);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffcbbfb1), width: 2 * s),
        borderRadius: BorderRadius.circular(24 * s),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(26 * s, 23 * s, 12 * s, 23 * s),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18 * s),
              child: SizedBox(
                width: 210 * s,
                height: 160 * s,
                child: thumbnail,
              ),
            ),
            SizedBox(width: 31 * s),
            Container(
              width: 1.8 * s,
              height: 126 * s,
              color: const Color(0xffcbbfb1),
            ),
            SizedBox(width: 32 * s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item?.label ?? 'Fotoğraftaki Tül',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _serif(47 * s),
                  ),
                  SizedBox(height: 10 * s),
                  Text(
                    'Seçili ürünün rengini değiştir.',
                    style: TextStyle(fontSize: 30 * s, color: _ink),
                  ),
                ],
              ),
            ),
            PopupMenuButton<bool>(
              tooltip: item == null
                  ? 'Orijinal renk'
                  : 'Orijinal renk ve şeffaflık',
              color: _cream,
              iconColor: _burgundy,
              onSelected: (opacity) {
                if (opacity) {
                  _editOpacity();
                } else {
                  _update(null, _opacity);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: false, child: Text('Orijinal renk')),
                if (item != null)
                  const PopupMenuItem(value: true, child: Text('Şeffaflık')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _swatch(String name, double s) {
    final color = catalogColors[name]!;
    final isOriginal =
        name != 'Krem' && name == widget.item?.sampleCurtain?.colorName;
    final sourceBurgundy =
        widget.item == null &&
        name == 'Bordo' &&
        widget.background?.analysis.curtain?.sourceBurgundy == true;
    final selected =
        _tint == color || (_tint == null && (isOriginal || sourceBurgundy));
    final swatch = switch (name) {
      'Siyah' => const Color(0xff1c1c1d),
      'Bordo' => const Color(burgundyFabricTone),
      'Krem' => const Color(creamFabricTone),
      'Pembe' => const Color(0xffe8aebc),
      _ => Color(color),
    };
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(24 * s),
        onTap: _canRecolor
            ? () => _update(isOriginal ? null : color, _opacity)
            : null,
        child: Column(
          children: [
            Container(
              width: 137 * s,
              height: 137 * s,
              padding: EdgeInsets.all(5 * s),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? _burgundy : Colors.transparent,
                  width: 4 * s,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        color:
                            ThemeData.estimateBrightnessForColor(swatch) ==
                                Brightness.dark
                            ? Colors.white
                            : _burgundy,
                        size: 57 * s,
                      )
                    : null,
              ),
            ),
            SizedBox(height: 5 * s),
            Text(
              name,
              style: TextStyle(
                color: selected ? _burgundy : _ink,
                fontSize: 30 * s,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _approvalNote(double s) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xfff6ead4),
      border: Border.all(color: _gold, width: 2 * s),
      borderRadius: BorderRadius.circular(22 * s),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16 * s, vertical: 16 * s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, color: _gold, size: 46 * s),
          SizedBox(width: 19 * s),
          Flexible(
            child: Text(
              (widget.item?.cutoutPng != null ||
                          widget.item?.product != null) &&
                      _validSamMask == null
                  ? 'Kesit maskesi kontrol ediliyor.'
                  : _canRecolor
                  ? 'Bu renk için firma onayı gerekli.'
                  : 'Bu üründe güvenilir bir bölge maskesi bulunamadı. Kaynak görsel korunur.',
              style: TextStyle(color: _burgundy, fontSize: 30 * s),
            ),
          ),
        ],
      ),
    ),
  );
}

class DesignSuggestionsPage extends StatefulWidget {
  const DesignSuggestionsPage({
    required this.placements,
    this.layerOrder = const [],
    this.alternatives = const [],
    this.background,
    this.curtainTint,
    this.roomWidth,
    this.roomHeight,
    this.onInspiration,
    this.onClear,
    this.onNavigate,
    super.key,
  });
  final Map<DecorItem, DecorPlacement> placements;
  final List<DecorItem> layerOrder;
  final List<DecorItem> alternatives;
  final RoomDesignBackground? background;
  final int? curtainTint;
  final double? roomWidth;
  final double? roomHeight;
  final VoidCallback? onInspiration;
  final VoidCallback? onClear;
  final ValueChanged<SuggestionDestination>? onNavigate;

  @override
  State<DesignSuggestionsPage> createState() => _DesignSuggestionsPageState();
}

class _DesignSuggestionsPageState extends State<DesignSuggestionsPage> {
  static const _cream = Color(0xfffaf4ec);
  static const _burgundy = Color(0xff701a30);
  static const _pink = Color(0xfff8e1e1);
  static const _gold = Color(0xffb78739);
  static const _ink = Color(0xff303031);
  static const _line = Color(0xffddcdbf);
  final _budget = TextEditingController();
  late final _currentScene = EditorController()
    ..openDesign(
      widget.placements,
      widget.layerOrder.isEmpty
          ? widget.placements.keys.toList()
          : widget.layerOrder,
    );
  final _proposedScene = EditorController();
  late final _width = TextEditingController(
    text: widget.roomWidth?.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: widget.roomHeight?.toString() ?? '',
  );

  @override
  void dispose() {
    _budget.dispose();
    _width.dispose();
    _height.dispose();
    _currentScene.dispose();
    _proposedScene.dispose();
    super.dispose();
  }

  double? _measure(String value) {
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    return parsed != null && parsed.isFinite && parsed > 0 ? parsed : null;
  }

  double _combinedWidth(Map<DecorItem, DecorPlacement> items) =>
      items.entries.fold(
        0,
        (sum, item) => sum + (item.key.widthCm ?? 0) * item.value.quantity,
      );

  @override
  Widget build(BuildContext context) {
    final items = widget.placements;
    final budgetText = _budget.text.trim();
    final grouped = RegExp(r'^\d{1,3}(?:\.\d{3})+(?:,\d{1,2})?$');
    final budget = priceFromText(
      grouped.hasMatch(budgetText)
          ? budgetText.replaceAll('.', '')
          : budgetText,
    );
    final width = _measure(_width.text);
    final height = _measure(_height.text);
    final total = knownTotal(items);
    final hasEstimates = items.keys.any((item) => item.hasEstimatedPrice);
    final hasEstimatedDimensions = items.keys.any(
      (item) => item.hasEstimatedDimensions,
    );
    final knownWidth = _combinedWidth(items);
    final knownTooHigh =
        height != null &&
        items.keys.any((item) => (item.heightCm ?? 0) > height);
    final missingMeasures = [
      for (final item in items.keys)
        if (item.widthCm == null || item.heightCm == null)
          "${item.label} için ${[if (item.widthCm == null) 'genişlik', if (item.heightCm == null) 'yükseklik'].join(' ve ')} kaydı eksik.",
    ];
    final incomplete =
        width == null || height == null || missingMeasures.isNotEmpty;
    var proposal = {
      for (final item in {...widget.layerOrder, ...items.keys})
        item: ?items[item],
    };
    final changed = <String>[];
    final invalid = [
      if (budgetText.isNotEmpty && budget == null)
        'Geçerli bir TL bütçesi girin.',
      if (_width.text.trim().isNotEmpty && width == null)
        'Genişliği pozitif cm olarak girin.',
      if (_height.text.trim().isNotEmpty && height == null)
        'Yüksekliği pozitif cm olarak girin.',
    ];
    for (final item in proposal.keys.toList()) {
      if (invalid.isNotEmpty) break;
      final placement = proposal[item]!;
      final budgetExceeded = budget != null && knownTotal(proposal) > budget;
      final widthExceeded = width != null && _combinedWidth(proposal) > width;
      final heightExceeded = height != null && (item.heightCm ?? 0) > height;
      if (!budgetExceeded && !widthExceeded && !heightExceeded) continue;
      final currentTotal = knownTotal(proposal);
      final currentWidth = _combinedWidth(proposal);
      final candidates =
          widget.alternatives.where((candidate) {
            if (item.catalogCategory == null ||
                candidate.catalogCategory != item.catalogCategory ||
                candidate.catalogSource == item.catalogSource ||
                (candidate.product != null &&
                    (!candidate.product!.available ||
                        candidate.product!.stock <
                            placement.quantity +
                                proposal.entries
                                    .where(
                                      (entry) =>
                                          entry.key.catalogSource ==
                                          candidate.catalogSource,
                                    )
                                    .fold<int>(
                                      0,
                                      (sum, entry) =>
                                          sum + entry.value.quantity,
                                    )))) {
              return false;
            }
            final price = candidate.unitPrice;
            if (budget != null) {
              if (price == null || item.unitPrice == null) return false;
              final nextTotal =
                  currentTotal + (price - item.unitPrice!) * placement.quantity;
              if (nextTotal > math.max(currentTotal, budget)) return false;
            }
            final candidateWidth = candidate.widthCm;
            if (width != null) {
              if (candidateWidth == null) return false;
              final nextWidth =
                  currentWidth +
                  (candidateWidth - (item.widthCm ?? 0)) * placement.quantity;
              if (nextWidth > math.max(currentWidth, width) ||
                  candidateWidth * placement.quantity > width &&
                      candidateWidth >= (item.widthCm ?? 0)) {
                return false;
              }
            }
            final candidateHeight = candidate.heightCm;
            if (height != null &&
                (candidateHeight == null ||
                    candidateHeight > math.max(height, item.heightCm ?? 0))) {
              return false;
            }
            return (budgetExceeded && price! < item.unitPrice!) ||
                (widthExceeded && candidateWidth! < (item.widthCm ?? 0)) ||
                (heightExceeded && candidateHeight! < item.heightCm!);
          }).toList()..sort((a, b) {
            if (heightExceeded) return a.heightCm!.compareTo(b.heightCm!);
            if (widthExceeded && !budgetExceeded) {
              return a.widthCm!.compareTo(b.widthCm!);
            }
            return a.unitPrice!.compareTo(b.unitPrice!);
          });
      if (candidates.isEmpty) continue;
      final candidate = candidates.first;
      var replacement = candidate;
      var instance = 0;
      while (proposal.containsKey(replacement) ||
          items.containsKey(replacement)) {
        replacement = candidate.asInstance('${++instance}');
      }
      proposal = {
        for (final entry in proposal.entries)
          (entry.key == item ? replacement : entry.key): entry.value,
      };
      changed.add('${item.label} → ${replacement.label}');
    }
    final tooWide = width != null && knownWidth > width;
    final overBudget = budget != null && total > budget;
    final hasWarning = tooWide || knownTooHigh || overBudget;
    final warnings = [
      ...invalid,
      if (overBudget)
        hasEstimates
            ? 'Tahmini toplam bütçeyi aşıyor.'
            : 'Bilinen fiyatlar bütçeyi aşıyor.',
      if (overBudget) 'Aşılan tutar ${priceLabel(total - budget)}.',
      if (width != null || height != null)
        for (final row in items.entries)
          if ((width != null &&
                  (row.key.widthCm ?? 0) * row.value.quantity > width) ||
              (height != null && (row.key.heightCm ?? 0) > height))
            '${row.key.label} girilen ölçülere sığmıyor.',
      if (tooWide)
        '${hasEstimatedDimensions ? 'Yaklaşık toplam' : 'Toplam'} genişlik ${_meters(knownWidth)} m, alanı aşıyor.',
      if (knownTooHigh)
        hasEstimatedDimensions
            ? 'Yaklaşık dekor yüksekliği alanı aşıyor.'
            : 'Dekor yüksekliği alanı aşıyor.',
      if (!tooWide && !knownTooHigh)
        incomplete
            ? 'Alan uyumu kontrol edilemedi.'
            : hasEstimatedDimensions
            ? 'Tahmini ürün ölçüleri girilen alana yaklaşık uyuyor.'
            : 'Kayıtlı ölçüler girilen alana uyuyor.',
      ...missingMeasures,
      if (hasUnknownPrice(items)) 'Bazı ürünlerin fiyatı bilinmiyor.',
    ];
    final proposalWidth = _combinedWidth(proposal);
    final completeProposalWidth =
        proposalWidth > 0 &&
        proposal.keys.every((item) => item.widthCm != null);
    final canApply = changed.isNotEmpty;
    final remainingBudget = budget != null && knownTotal(proposal) > budget;
    final remainingArea =
        (width != null && proposalWidth > width) ||
        (height != null &&
            proposal.keys.any((item) => (item.heightCm ?? 0) > height));
    final remaining = [
      if (remainingBudget) 'Bütçe aşımı sürüyor.',
      if (remainingArea) 'Alan aşımı sürüyor.',
    ].join(' ');
    final title = canApply
        ? '${changed.join(' · ')}\nÖnerilen toplam ${priceLabel(knownTotal(proposal))}. $remaining'
        : hasWarning
        ? 'Aynı kategoride, gereken adedi karşılayan ve diğer sınırları kötüleştirmeden aşımı azaltan ürün bulunamadı.'
        : incomplete
        ? 'Öneri için katalog ölçülerini ve bütçeyi kontrol edin.'
        : 'Mevcut düzen için değişiklik önerilmiyor.';
    _proposedScene.openDesign(proposal, proposal.keys.toList());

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
        bottomNavigationBar: _navigation(),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pageWidth = constraints.maxWidth.clamp(0.0, 560.0);
              final s = pageWidth / 899;
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Center(
                  child: SizedBox(
                    width: pageWidth,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 36 * s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(s),
                          SizedBox(height: 20 * s),
                          Text(
                            'Akıllı Öneriler',
                            textAlign: TextAlign.center,
                            style: _serif(64 * s),
                          ),
                          SizedBox(height: 12 * s),
                          Row(
                            children: [
                              SizedBox(
                                width: 100 * s,
                                child: const Divider(color: _gold),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18 * s,
                                  ),
                                  child: Text(
                                    'Alanınıza ve bütçenize göre en uygun dekor düzenlemelerini öneriyoruz.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _ink,
                                      fontSize: 28 * s,
                                      height: 1.23,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 100 * s,
                                child: const Divider(color: _gold),
                              ),
                            ],
                          ),
                          SizedBox(height: 31 * s),
                          _detailsCard(s, width, height, total, hasEstimates),
                          SizedBox(height: 25 * s),
                          _statusCard(s, warnings.join(' '), hasWarning),
                          SizedBox(height: 24 * s),
                          _proposalCard(
                            s,
                            title,
                            changed.toSet(),
                            completeProposalWidth
                                ? '${_meters(proposalWidth)} m'
                                : null,
                            canApply
                                ? () => Navigator.pop(context, proposal)
                                : null,
                          ),
                          SizedBox(height: 17 * s),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: _gold,
                                size: 36 * s,
                              ),
                              SizedBox(width: 12 * s),
                              Flexible(
                                child: Text(
                                  hasEstimatedDimensions
                                      ? 'Alan önerisi tahmini ölçülere dayanır. Yerleşim için mekânı ölçün.'
                                      : 'Öneri, kayıtlı ölçü ve fiyatlara göre hazırlanır.',
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 25 * s,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Align(
                            child: TextButton(
                              onPressed: widget.onInspiration,
                              style: TextButton.styleFrom(
                                foregroundColor: _burgundy,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.image_outlined, size: 42 * s),
                                  SizedBox(width: 18 * s),
                                  Text(
                                    'İlhama Göz At',
                                    style: _serif(31 * s).copyWith(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  SizedBox(width: 10 * s),
                                  Icon(Icons.arrow_forward, size: 37 * s),
                                ],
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
  }

  TextStyle _serif(double size, {Color color = _burgundy}) => TextStyle(
    color: color,
    fontFamily: 'serif',
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  String _meters(double cm) =>
      (cm / 100).toStringAsFixed(1).replaceAll('.', ',');

  Widget _header(double s) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: 131 * s),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/editor/color_screen_lotus.png',
              height: 43 * s,
              excludeFromSemantics: true,
            ),
            Text(
              'DEKORA',
              style: TextStyle(
                color: _burgundy,
                fontFamily: 'serif',
                fontSize: 56 * s,
                letterSpacing: 5 * s,
                height: 1,
              ),
            ),
            SizedBox(height: 7 * s),
            Text(
              'ETKİNLİK DEKORASYONU',
              style: TextStyle(
                color: _gold,
                fontSize: 14 * s,
                letterSpacing: 5 * s,
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<SuggestionDestination>(
              tooltip: 'Menü',
              onSelected: widget.onNavigate,
              icon: Icon(Icons.menu, color: _burgundy, size: 47 * s),
              itemBuilder: (_) => [
                for (final (label, _, destination)
                    in CustomerBottomMenu.destinations)
                  PopupMenuItem(value: destination, child: Text(label)),
                if (widget.onClear != null)
                  PopupMenuItem(
                    key: const Key('clearButton'),
                    onTap: widget.onClear,
                    child: const Text('Temizle'),
                  ),
              ],
              enabled: widget.onNavigate != null || widget.onClear != null,
            ),
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: widget.onInspiration,
                  tooltip: 'İlhamlar ve Favoriler',
                  icon: Icon(
                    Icons.favorite_border,
                    color: _burgundy,
                    size: 48 * s,
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    color: _burgundy,
                    size: 46 * s,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _detailsCard(
    double s,
    double? width,
    double? height,
    int total,
    bool hasEstimates,
  ) {
    final area = width != null && height != null
        ? '${_meters(width)} × ${_meters(height)} m'
        : null;
    final formattedTotal = priceLabel(total)
        .replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+(?:,| TL))'), (_) => '.');
    return DecoratedBox(
      decoration: _frame(s, _line),
      child: Padding(
        padding: EdgeInsets.all(19 * s),
        child: Row(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 373 / 250,
                child: _scene(_currentScene, s),
              ),
            ),
            SizedBox(width: 17 * s),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: _line, width: 1.5 * s),
                  ),
                ),
                padding: EdgeInsets.only(left: 22 * s, right: 4 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.zoom_out_map, size: 43 * s, color: _gold),
                        SizedBox(width: 17 * s),
                        Flexible(
                          child: Text(
                            area == null ? 'Alan' : 'Alan  $area',
                            maxLines: 2,
                            style: area == null
                                ? TextStyle(fontSize: 25 * s, color: _ink)
                                : _serif(27 * s),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _numberField(_width, 'Genişlik', 'cm', s),
                        ),
                        SizedBox(width: 10 * s),
                        Expanded(
                          child: _numberField(_height, 'Yükseklik', 'cm', s),
                        ),
                      ],
                    ),
                    Divider(color: _line, height: 20 * s),
                    Row(
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          size: 43 * s,
                          color: _gold,
                        ),
                        SizedBox(width: 17 * s),
                        Expanded(
                          child: _numberField(
                            _budget,
                            'Bütçe',
                            'TL',
                            s,
                            prominent: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5 * s),
                    Text(
                      '${hasEstimates ? 'Tahmini toplam' : 'Bilinen toplam'} · $formattedTotal',
                      style: TextStyle(fontSize: 20 * s, color: _ink),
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

  Widget _numberField(
    TextEditingController controller,
    String label,
    String unit,
    double s, {
    bool prominent = false,
  }) => TextField(
    controller: controller,
    onChanged: (_) => setState(() {}),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: _serif((prominent ? 33 : 24) * s),
    decoration: InputDecoration(
      isDense: true,
      labelText: label,
      suffixText: unit,
      labelStyle: TextStyle(fontSize: 20 * s, color: _ink),
      suffixStyle: TextStyle(fontSize: 19 * s, color: _ink),
      contentPadding: EdgeInsets.symmetric(vertical: 8 * s),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: _line),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: _gold),
      ),
    ),
  );

  BoxDecoration _frame(double s, Color line) => BoxDecoration(
    border: Border.all(color: line, width: 1.5 * s),
    borderRadius: BorderRadius.circular(26 * s),
  );

  Widget _statusCard(double s, String message, bool warning) {
    final color = warning ? const Color(0xff9e1236) : _burgundy;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warning ? _pink : const Color(0xfff4eade),
        borderRadius: BorderRadius.circular(24 * s),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25 * s, vertical: 15 * s),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              warning ? Icons.warning_amber_rounded : Icons.info_outline,
              color: warning ? color : _gold,
              size: 51 * s,
            ),
            SizedBox(width: 17 * s),
            Flexible(
              child: Text(message, style: _serif(32 * s, color: color)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _proposalCard(
    double s,
    String title,
    Set<String> changed,
    String? width,
    VoidCallback? apply,
  ) => DecoratedBox(
    decoration: _frame(s, _gold),
    child: Padding(
      padding: EdgeInsets.all(23 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 17 * s),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  color: _gold,
                  size: 62 * s,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _serif(41 * s)),
                    if (changed.isNotEmpty)
                      Text(
                        changed.join(', '),
                        style: TextStyle(fontSize: 24 * s, color: _ink),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 22 * s),
          AspectRatio(
            aspectRatio: 780 / 348,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _scene(_proposedScene, s),
                if (width != null)
                  Positioned(
                    top: 15 * s,
                    right: 24 * s,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xfffcf0db),
                        borderRadius: BorderRadius.circular(16 * s),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 17 * s,
                          vertical: 10 * s,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.sync_alt, color: _gold, size: 43 * s),
                            SizedBox(width: 11 * s),
                            Text(width, style: _serif(32 * s)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 22 * s),
          FilledButton(
            onPressed: apply,
            style: FilledButton.styleFrom(
              minimumSize: Size(0, 83 * s),
              backgroundColor: _burgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25 * s),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Öneriyi Uygula',
                  style: _serif(
                    37 * s,
                    color: apply == null ? _ink : Colors.white,
                  ),
                ),
                SizedBox(width: 18 * s),
                Icon(Icons.arrow_forward, size: 42 * s),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _scene(EditorController controller, double s) {
    final background = widget.background;
    return ClipRRect(
      borderRadius: BorderRadius.circular(19 * s),
      child: IgnorePointer(
        child: RoomPreview(
          controller: controller,
          roomPhoto: background?.photo,
          roomAnalysis: background?.analysis,
          roomPhotoLabel: background?.generated == true
              ? generatedRoomPreviewLabel
              : null,
          curtainTint: widget.curtainTint,
        ),
      ),
    );
  }

  Widget _navigation() => CustomerBottomMenu(
    selected: SuggestionDestination.home,
    onNavigate: widget.onNavigate,
    background: _cream,
    foreground: _burgundy,
    border: _line,
  );
}

class DesignSummaryPage extends StatelessWidget {
  const DesignSummaryPage({
    required this.design,
    required this.store,
    required this.composition,
    this.onNavigate,
    super.key,
  });

  final SavedDesign design;
  final DeliveryStore store;
  final Uint8List composition;
  final ValueChanged<SuggestionDestination>? onNavigate;

  static const _cream = Color(0xfffaf3eb);
  static const _burgundy = Color(0xff76152b);
  static const _gold = Color(0xffb48541);
  static const _ink = Color(0xff332730);
  static const _line = Color(0xffded0c4);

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

  Future<void> _share(BuildContext context) async {
    try {
      await store.share('request', [design.toJson()]);
    } catch (_) {
      if (context.mounted) {
        showDeliveryMessage(context, 'Talep paketi paylaşıma açılamadı.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = design.placements;
    final known = items.entries
        .where((entry) => entry.key.unitPrice != null)
        .toList();
    final total = knownTotal(items);
    final hasEstimates = items.keys.any((item) => item.hasEstimatedPrice);
    final allUnknown = known.isEmpty && items.isNotEmpty;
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
        bottomNavigationBar: _navigation(),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, limits) {
              final width = limits.maxWidth.clamp(0.0, 560.0);
              final s = width / 909;
              return SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25 * s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(s),
                          SizedBox(height: 15 * s),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(25 * s),
                            child: ColoredBox(
                              color: const Color(0xfff0e5d7),
                              child: AspectRatio(
                                aspectRatio: 859 / 372,
                                child: Image.memory(
                                  composition,
                                  fit: BoxFit.contain,
                                  semanticLabel: 'Mevcut tasarım önizlemesi',
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              9 * s,
                              20 * s,
                              0,
                              13 * s,
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Etkinlik: ',
                                    style: _serif(36 * s, color: _ink),
                                  ),
                                  TextSpan(
                                    text: design.event ?? 'Seçilmedi',
                                    style: _serif(36 * s),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Divider(
                            color: _gold,
                            thickness: 1.5 * s,
                            height: 1.5 * s,
                          ),
                          SizedBox(height: 22 * s),
                          _products(s),
                          SizedBox(height: 25 * s),
                          _total(
                            s,
                            allUnknown ? 'Hesaplanamadı' : _price(total),
                            partial:
                                known.isNotEmpty &&
                                known.length != items.length,
                          ),
                          SizedBox(height: 14 * s),
                          if (hasEstimates)
                            _note(
                              'Tahmini ürün fiyatları firma teklifi değildir.',
                              s,
                            ),
                          _note(
                            'Kurulum ve taşıma bedeli ayrıca hesaplanır.',
                            s,
                          ),
                          SizedBox(height: 5 * s),
                          _note(
                            'Renk seçimi, firma onayı ile kesinleştirilmelidir.',
                            s,
                          ),
                          SizedBox(height: 26 * s),
                          _action(
                            s,
                            Icons.share_outlined,
                            'Talep Paketini Paylaş',
                            () => _share(context),
                            filled: true,
                          ),
                          SizedBox(height: 17 * s),
                          _action(
                            s,
                            Icons.edit_outlined,
                            'Tasarımı Düzenle',
                            () => Navigator.pop(context),
                          ),
                          SizedBox(height: 25 * s),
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
  }

  Widget _header(double s) => Column(
    children: [
      SizedBox(height: 15 * s),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 58 * s,
            child: const Divider(color: _gold),
          ),
          SizedBox(width: 20 * s),
          Flexible(
            child: Text(
              'DEKORA',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                color: _burgundy,
                fontSize: 57 * s,
                letterSpacing: 4 * s,
                height: 1,
              ),
            ),
          ),
          SizedBox(width: 20 * s),
          SizedBox(
            width: 58 * s,
            child: const Divider(color: _gold),
          ),
        ],
      ),
      Text(
        'ETKİNLİK DEKORASYONU',
        textAlign: TextAlign.center,
        style: TextStyle(color: _gold, fontSize: 15 * s, letterSpacing: 6 * s),
      ),
      SizedBox(height: 25 * s),
      Text('Tasarım Özeti', textAlign: TextAlign.center, style: _serif(64 * s)),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 55 * s,
            child: const Divider(color: _gold),
          ),
          SizedBox(width: 8 * s),
          Image.asset(
            'assets/editor/color_screen_lotus.png',
            height: 30 * s,
            excludeFromSemantics: true,
          ),
          SizedBox(width: 8 * s),
          SizedBox(
            width: 55 * s,
            child: const Divider(color: _gold),
          ),
        ],
      ),
    ],
  );

  Widget _products(double s) {
    final rows = design.placements.entries.toList();
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(21 * s),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16 * s, vertical: 5 * s),
        child: rows.isEmpty
            ? Padding(
                padding: EdgeInsets.all(18 * s),
                child: Text(
                  'Tasarımda ürün yok.',
                  style: TextStyle(color: _ink, fontSize: 27 * s),
                ),
              )
            : Column(
                children: [
                  for (final (index, row) in rows.indexed) ...[
                    if (index > 0) Divider(height: 1.5 * s, color: _line),
                    _row(row.key, row.value, s),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _row(DecorItem item, DecorPlacement placement, double s) {
    final quantity = placement.quantity;
    final tint = placement.tint;
    final color = tint == null
        ? item.sampleCurtain?.colorName ?? 'Kaynak renk'
        : catalogColors.entries
                  .where((entry) => entry.value == tint)
                  .map((entry) => entry.key)
                  .firstOrNull ??
              'Seçili renk';
    final dimensions = item.widthCm != null && item.heightCm != null
        ? '\n${item.hasEstimatedDimensions ? 'Yaklaşık ' : ''}${item.widthCm!.toStringAsFixed(1)} × ${item.heightCm!.toStringAsFixed(1)} cm'
        : '';
    final unitPrice = item.unitPrice;
    final unitLabel = switch (unitPrice) {
      null => 'Fiyat bilinmiyor',
      final price when item.hasEstimatedPrice => 'Tahmini ${_price(price)}',
      final price => _price(price),
    };
    final image = Opacity(
      opacity: placement.opacity,
      child: DecorArt(item: item, tint: tint),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6 * s),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15 * s),
            child: ColoredBox(
              color: const Color(0xfff1e4d7),
              child: SizedBox(width: 124 * s, height: 74 * s, child: image),
            ),
          ),
          SizedBox(width: 20 * s),
          Expanded(
            flex: 39,
            child: Text(
              '${item.label}\n$color · %${(placement.scale * 100).round()}$dimensions',
              style: _serif(28 * s, color: _ink),
            ),
          ),
          SizedBox(width: 10 * s),
          Expanded(
            flex: 30,
            child: Text(
              '$quantity × $unitLabel',
              textAlign: TextAlign.center,
              style: TextStyle(color: _ink, fontSize: 26 * s),
            ),
          ),
          SizedBox(width: 10 * s),
          Expanded(
            flex: 25,
            child: Text(
              unitPrice == null ? '—' : _price(unitPrice * quantity),
              textAlign: TextAlign.end,
              style: _serif(28 * s),
            ),
          ),
        ],
      ),
    );
  }

  Widget _total(double s, String amount, {required bool partial}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xfff2e4d4),
          borderRadius: BorderRadius.circular(23 * s),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(25 * s, 10 * s, 11 * s, 10 * s),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tahmini Toplam', style: _serif(36 * s)),
                    if (partial)
                      Text(
                        'Bilinen fiyatların toplamı',
                        style: TextStyle(color: _ink, fontSize: 22 * s),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 12 * s),
              Flexible(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _burgundy,
                    borderRadius: BorderRadius.circular(18 * s),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 22 * s,
                      vertical: 8 * s,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        amount,
                        style: _serif(36 * s, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _note(String note, double s) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 7 * s),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: _gold, size: 31 * s),
        SizedBox(width: 14 * s),
        Expanded(
          child: Text(
            note,
            style: TextStyle(color: _ink, fontSize: 24 * s),
          ),
        ),
      ],
    ),
  );

  Widget _action(
    double s,
    IconData icon,
    String label,
    VoidCallback action, {
    bool filled = false,
  }) {
    final foreground = filled ? Colors.white : _burgundy;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(35 * s),
    );
    final body = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42 * s),
          SizedBox(width: 19 * s),
          SizedBox(
            height: 37 * s,
            child: VerticalDivider(
              width: 10 * s,
              color: filled ? Colors.white : _gold,
            ),
          ),
          SizedBox(width: 17 * s),
          Text(label, style: _serif(35 * s, color: foreground)),
        ],
      ),
    );
    final minimumSize = Size(0, (filled ? 81 : 72) * s);
    return filled
        ? FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(
              backgroundColor: _burgundy,
              foregroundColor: foreground,
              shape: shape,
              minimumSize: minimumSize,
            ),
            child: body,
          )
        : OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(
              foregroundColor: foreground,
              side: BorderSide(color: _burgundy, width: 2 * s),
              shape: shape,
              minimumSize: minimumSize,
            ),
            child: body,
          );
  }

  Widget _navigation() => CustomerBottomMenu(
    selected: SuggestionDestination.events,
    onNavigate: onNavigate,
    background: _cream,
    foreground: _burgundy,
    border: _line,
  );
}
