import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/bottom_menu_icons.dart';
import '../app/delivery_layout.dart';
import '../app/delivery_store.dart';
import '../room_analysis/room_analysis_client.dart';
import 'catalog_product.dart';
import 'decor_item.dart';
import 'design_store.dart';
import 'editor_controller.dart';
import 'room_preview.dart';

int knownTotal(Map<DecorItem, DecorPlacement> items) => items.entries.fold(
  0,
  (total, row) => total + (row.key.product?.price ?? 0) * row.value.quantity,
);

bool hasUnknownPrice(Map<DecorItem, DecorPlacement> items) =>
    items.keys.any((item) => item.product == null);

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
                            onPressed: () => Navigator.pop(context, (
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
    final isBurgundyCurtain = _tint == catalogColors['Bordo'] &&
        item?.sampleCurtain?.colorName != 'Bordo' &&
        (item == null ||
            item.sampleCurtain != null ||
            item.catalogCategory == 'Fon Perde');
    final Widget thumbnail;
    if (item == null) {
      thumbnail = Image.memory(
        widget.background!.analysis.curtain!.cutout,
        fit: BoxFit.contain,
      );
    } else if (item.sampleCurtain case final sample?) {
      thumbnail = isBurgundyCurtain
          ? Image.asset(item.assetPath!, fit: BoxFit.contain)
          : Image.asset(sample.thumbnail, fit: BoxFit.cover);
    } else if (item.product case final product?) {
      thumbnail = Image.memory(product.png, fit: BoxFit.contain);
    } else if (item.assetPath case final asset?) {
      thumbnail = Image.asset(asset, fit: BoxFit.contain);
    } else {
      thumbnail = Icon(item.icon, size: 70 * s, color: _burgundy);
    }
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
                child: isBurgundyCurtain
                    ? ColorFiltered(
                        colorFilter: burgundyFabricFilter(item),
                        child: thumbnail,
                      )
                    : thumbnail,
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
    final isOriginal = name == widget.item?.sampleCurtain?.colorName;
    final sourceBurgundy =
        widget.item == null &&
        name == 'Bordo' &&
        widget.background?.analysis.curtain?.sourceBurgundy == true;
    final selected =
        _tint == color || (_tint == null && (isOriginal || sourceBurgundy));
    final swatch = switch (name) {
      'Siyah' => const Color(0xff1c1c1d),
      'Bordo' => const Color(burgundyFabricTone),
      'Krem' => const Color(0xffeee1c9),
      'Pembe' => const Color(0xfff1b7ca),
      _ => Color(color),
    };
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(24 * s),
        onTap: () => _update(isOriginal ? null : color, _opacity),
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
              'Bu renk için firma onayı gerekli.',
              style: TextStyle(color: _burgundy, fontSize: 30 * s),
            ),
          ),
        ],
      ),
    ),
  );
}

enum SuggestionDestination { home, events, profile }

class DesignSuggestionsPage extends StatefulWidget {
  const DesignSuggestionsPage({
    required this.placements,
    this.layerOrder = const [],
    this.background,
    this.curtainTint,
    this.roomWidth,
    this.roomHeight,
    this.onInspiration,
    this.onNavigate,
    super.key,
  });
  final Map<DecorItem, DecorPlacement> placements;
  final List<DecorItem> layerOrder;
  final RoomDesignBackground? background;
  final int? curtainTint;
  final double? roomWidth;
  final double? roomHeight;
  final VoidCallback? onInspiration;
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
        (sum, item) =>
            sum + (item.key.product?.width ?? 0) * item.value.quantity,
      );

  int _knownCost(Map<DecorItem, DecorPlacement> items) => items.entries.fold(
    0,
    (sum, item) => sum + (item.key.unitPrice ?? 0) * item.value.quantity,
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
    final total = _knownCost(items);
    final knownWidth = _combinedWidth(items);
    final knownTooHigh =
        height != null &&
        items.keys.any((item) => (item.product?.height ?? 0) > height);
    final missingMeasures = [
      for (final item in items.keys)
        if (item.product?.width == null || item.product?.height == null)
          "${item.label} için ${[if (item.product?.width == null) 'genişlik', if (item.product?.height == null) 'yükseklik'].join(' ve ')} kaydı eksik.",
    ];
    final incomplete =
        width == null || height == null || missingMeasures.isNotEmpty;
    final proposal = Map.of(items);
    final changed = <String>[];
    if (height != null) {
      for (final item in items.keys.where(
        (item) => (item.product?.height ?? 0) > height,
      )) {
        proposal.remove(item);
        changed.add(item.label);
      }
    }
    while ((width != null && _combinedWidth(proposal) > width) ||
        (budget != null && _knownCost(proposal) > budget)) {
      final economical = budget != null && _knownCost(proposal) > budget;
      num contribution(DecorItem item) =>
          economical ? item.unitPrice ?? 0 : item.product?.width ?? 0;
      final candidates =
          proposal.keys.where((item) => contribution(item) > 0).toList()
            ..sort((a, b) => contribution(b).compareTo(contribution(a)));
      if (candidates.isEmpty) break;
      final item = candidates.first;
      final entry = proposal[item]!;
      changed.add(item.label);
      if (entry.quantity == 1) {
        proposal.remove(item);
      } else {
        proposal[item] = entry.copyWith(quantity: entry.quantity - 1);
      }
    }
    final tooWide = width != null && knownWidth > width;
    final overBudget = budget != null && total > budget;
    final hasWarning = tooWide || knownTooHigh || overBudget;
    final warnings = [
      if (overBudget) 'Bilinen fiyatlar bütçeyi aşıyor.',
      if (tooWide) 'Dekor genişliği ${_meters(knownWidth)} m, alanı aşıyor.',
      if (knownTooHigh) 'Dekor yüksekliği alanı aşıyor.',
      if (!tooWide && !knownTooHigh)
        incomplete
            ? 'Alan uyumu kontrol edilemedi.'
            : 'Kayıtlı ölçüler girilen alana uyuyor.',
      ...missingMeasures,
      if (items.keys.any((item) => item.unitPrice == null))
        'Bazı ürünlerin fiyatı bilinmiyor.',
    ];
    final proposalWidth = _combinedWidth(proposal);
    final completeProposalWidth =
        proposalWidth > 0 &&
        proposal.keys.every((item) => item.product?.width != null);
    final canApply = changed.isNotEmpty;
    final title = canApply
        ? completeProposalWidth && tooWide
              ? 'Yan ürünleri azaltarak ${_meters(proposalWidth)} m genişliğe uyarlayın.'
              : 'Ürünleri veya adetlerini azaltın.'
        : incomplete
        ? 'Öneri için kayıtlı ölçüleri ve bütçeyi kontrol edin.'
        : 'Mevcut düzen için değişiklik önerilmiyor.';
    _proposedScene.openDesign(proposal, _currentScene.layerOrder);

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
                          _detailsCard(s, width, height, total),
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
                                  'Öneri, kayıtlı ölçü ve fiyatlara göre hazırlanır.',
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
                    in _CustomerBottomMenu.destinations)
                  PopupMenuItem(value: destination, child: Text(label)),
              ],
              enabled: widget.onNavigate != null,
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

  Widget _detailsCard(double s, double? width, double? height, int total) {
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
                      'Bilinen toplam · $formattedTotal',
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

  Widget _navigation() => _CustomerBottomMenu(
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
    final total = known.fold(
      0,
      (sum, entry) => sum + entry.key.unitPrice! * entry.value.quantity,
    );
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
                    _row(row.key, row.value.quantity, s),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _row(DecorItem item, int quantity, double s) {
    final unitPrice = item.unitPrice;
    final thumbnail = item.sampleCurtain?.thumbnail ?? item.assetPath;
    final product = item.product;
    final Widget image;
    if (product != null) {
      image = Image.memory(product.png, fit: BoxFit.contain);
    } else if (thumbnail != null) {
      image = Image.asset(
        thumbnail,
        fit: item.sampleCurtain != null ? BoxFit.cover : BoxFit.contain,
      );
    } else {
      image = Icon(item.icon, size: 46 * s, color: _gold);
    }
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
            child: Text(item.label, style: _serif(28 * s, color: _ink)),
          ),
          SizedBox(width: 10 * s),
          Expanded(
            flex: 30,
            child: Text(
              '$quantity × ${unitPrice == null ? 'Fiyat bilinmiyor' : _price(unitPrice)}',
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

  Widget _navigation() => _CustomerBottomMenu(
    selected: SuggestionDestination.events,
    onNavigate: onNavigate,
    background: _cream,
    foreground: _burgundy,
    border: _line,
  );
}

class _CustomerBottomMenu extends StatelessWidget {
  const _CustomerBottomMenu({
    required this.selected,
    required this.onNavigate,
    required this.background,
    required this.foreground,
    required this.border,
  });

  static const destinations = [
    ('Keşfet', BottomMenuIcons.explore, SuggestionDestination.home),
    ('Tasarımlarım', BottomMenuIcons.designs, SuggestionDestination.events),
    ('Profil', BottomMenuIcons.profile, SuggestionDestination.profile),
  ];

  final SuggestionDestination selected;
  final ValueChanged<SuggestionDestination>? onNavigate;
  final Color background;
  final Color foreground;
  final Color border;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      border: Border(top: BorderSide(color: border)),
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
                  for (final (label, icon, destination) in destinations)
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
    final selected = destination == this.selected;
    final color = selected ? foreground : const Color(0xff656265);
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onNavigate == null ? null : () => onNavigate!(destination),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8 * s, 11 * s, 8 * s, 8 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 44 * s),
              SizedBox(height: 5 * s),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 25 * s,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 10 * s),
              Container(
                width: 128 * s,
                height: 6 * s,
                decoration: BoxDecoration(
                  color: selected ? foreground : Colors.transparent,
                  borderRadius: BorderRadius.circular(3 * s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
