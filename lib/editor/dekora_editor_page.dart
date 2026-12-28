import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../app/delivery_store.dart';
import '../ar_experiment/evimde_gor_page.dart';
import '../room_analysis/room_analysis_client.dart';
import '../room_analysis/room_photo_page.dart';
import 'decor_item.dart';
import 'catalog_product.dart';
import 'design_review_pages.dart';
import 'design_store.dart';
import 'editor_controller.dart';
import 'room_preview.dart';

typedef EditorDraft = ({
  String id,
  String? savedId,
  String name,
  String? event,
  Map<DecorItem, DecorPlacement> placements,
  List<DecorItem> layerOrder,
  RoomDesignBackground? background,
  int? curtainTint,
});

class DekoraEditorPage extends StatefulWidget {
  const DekoraEditorPage({
    this.designStore,
    this.initialDesign,
    this.draft,
    this.background,
    this.onDraftChanged,
    this.event,
    this.products = const [],
    this.deliveryStore,
    this.onSuggestionsInspiration,
    this.onSuggestionsNavigate,
    super.key,
  });
  final DesignStore? designStore;
  final SavedDesign? initialDesign;
  final EditorDraft? draft;
  final RoomDesignBackground? background;
  final ValueChanged<EditorDraft>? onDraftChanged;
  final String? event;
  final List<CatalogProduct> products;
  final DeliveryStore? deliveryStore;
  final VoidCallback? onSuggestionsInspiration;
  final ValueChanged<SuggestionDestination>? onSuggestionsNavigate;

  @override
  State<DekoraEditorPage> createState() => _DekoraEditorPageState();
}

class _DekoraEditorPageState extends State<DekoraEditorPage> {
  late final EditorController _controller;
  final GlobalKey _compositionKey = GlobalKey();
  bool _exportingComposition = false;
  bool _openingAr = false;
  late final DesignStore _designStore;
  String? _designId;
  String _designName = '';
  bool _saving = false;
  RoomDesignBackground? _roomBackground;
  bool _photoCurtainSelected = false;
  int? _photoCurtainTint;
  String? _event;
  String? _catalogCategory;
  late final DeliveryStore _deliveryStore =
      widget.deliveryStore ?? DeliveryStore();
  late final String _draftId =
      widget.draft?.id ?? DateTime.now().microsecondsSinceEpoch.toString();

  @override
  void initState() {
    super.initState();
    _controller = EditorController();
    _designStore = widget.designStore ?? DesignStore();
    _event = widget.event;
    if (widget.initialDesign case final design?) _restore(design);
    if (widget.draft case final draft?) {
      _designId = draft.savedId;
      _designName = draft.name;
      _event = draft.event ?? _event;
      _roomBackground = draft.background;
      _photoCurtainTint = draft.curtainTint;
      _controller.openDesign(draft.placements, draft.layerOrder);
    }
    if (widget.background case final background?) {
      _roomBackground = background;
      _photoCurtainTint = null;
      _attachRoomCutouts(background);
    }
    _controller.addListener(_refresh);
  }

  void _refresh() => setState(() {
    if (_controller.selectedItem != null) _photoCurtainSelected = false;
  });

  Future<void> _chooseRoom() async {
    final background = await Navigator.of(context).push<RoomDesignBackground>(
      MaterialPageRoute<RoomDesignBackground>(
        builder: (_) => RoomPhotoPage(onNavigate: widget.onSuggestionsNavigate),
      ),
    );
    if (!mounted || background == null) return;
    setState(() {
      _roomBackground = background;
      _photoCurtainSelected = false;
      _photoCurtainTint = null;
    });
    _attachRoomCutouts(background);
  }

  List<DecorItem> _photoItems(RoomDesignBackground room) => [
    for (final cutout in room.analysis.approvedCutouts)
      DecorItem.photoCutout(
        cutout.id,
        cutout.png,
        cutout.bounds.width *
            room.analysis.size.aspectRatio /
            cutout.bounds.height,
        label: cutout.name,
        category: cutout.category,
        photoBounds: room.generated ? null : cutout.bounds,
        sourceAnalysisId: room.generated ? null : room.analysis.analysisId,
      ),
  ];

  void _attachRoomCutouts(RoomDesignBackground room) {
    final items = room.generated ? <DecorItem>[] : _photoItems(room);
    _controller.attachPhotoCutouts(room.analysis.analysisId, items);
    if (items.isNotEmpty) {
      _catalogCategory = room.analysis.approvedCutouts.first.category;
    }
  }

  Future<void> _saveDesign() async {
    if (_saving) return;
    final form = GlobalKey<FormState>();
    var name = _designName;
    final enteredName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tasarımı Kaydet'),
        content: Form(
          key: form,
          child: TextFormField(
            key: const Key('designNameField'),
            initialValue: name,
            autofocus: true,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Tasarım adı'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Bir tasarım adı girin.'
                : null,
            onSaved: (value) => name = value!.trim(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            key: const Key('confirmSaveDesign'),
            onPressed: () {
              if (!form.currentState!.validate()) return;
              form.currentState!.save();
              Navigator.pop(context, name);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (!mounted || enteredName == null) return;
    setState(() => _saving = true);
    final placements = _controller.placements;
    final layers = _controller.layerOrder;
    final background = _roomBackground;
    final curtainTint = _photoCurtainTint;
    Uint8List? cover;
    if (widget.deliveryStore != null) {
      try {
        cover = await _capturePreview();
      } catch (_) {
        // Önizleme üretilemese de düzenin kendisini sakla.
      }
    }
    final id = _designId ?? _draftId;
    final design = SavedDesign(
      id: id,
      name: enteredName,
      placements: placements,
      layerOrder: layers,
      event: _event,
      previewPng: cover,
      localBackground: background,
      localCurtainTint: curtainTint,
    );
    try {
      await _designStore.save(design);
      if (!mounted) return;
      setState(() {
        _designId = id;
        _designName = enteredName;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tasarım kaydedildi.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tasarım kaydedilemedi. Düzeniniz korunuyor; tekrar deneyin.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _restore(SavedDesign design) {
    _designId = design.id;
    _designName = design.name;
    _event = design.event ?? _event;
    _roomBackground = design.localBackground;
    if (_roomBackground != null) _catalogCategory = 'Diğer';
    _photoCurtainSelected = false;
    _photoCurtainTint = design.localCurtainTint;
    _controller.openDesign(design.placements, design.layerOrder);
  }

  Future<void> _color() async {
    final selected = _controller.selectedItem;
    final background = _roomBackground;
    final editCurtain =
        _photoCurtainSelected &&
        background != null &&
        !background.generated &&
        background.analysis.curtain != null;
    if (selected == null && !editCurtain) return;
    final result = await Navigator.of(context)
        .push<({int? tint, double opacity})>(
          MaterialPageRoute(
            builder: (_) => DecorColorPage(
              item: selected,
              placement: selected == null
                  ? null
                  : _controller.placementOf(selected),
              placements: _controller.placements,
              layerOrder: _controller.layerOrder,
              background: background,
              curtainTint: _photoCurtainTint,
            ),
          ),
        );
    if (mounted && result != null) {
      if (editCurtain && identical(background, _roomBackground)) {
        setState(() => _photoCurtainTint = result.tint);
      } else if (selected != null) {
        _controller.personalize(
          selected,
          tint: result.tint,
          opacity: result.opacity,
        );
      }
    }
  }

  void _navigateFromReview(SuggestionDestination destination) {
    if (destination == SuggestionDestination.room) {
      Navigator.of(context).pop();
      _chooseRoom();
    } else {
      _rememberDraft();
      widget.onSuggestionsNavigate?.call(destination);
    }
  }

  void _clearFromSuggestions() {
    Navigator.of(context).pop();
    _controller.clear();
  }

  List<DecorItem> _availableProducts() {
    final products = widget.products.where(
      (p) =>
          (p.event == _event || _event == null) &&
          p.stock > 0 &&
          p.available &&
          !(p.event == 'Kına' &&
              p.category == 'Fon Perde' &&
              p.name.trim().toLowerCase() == 'test perdesi'),
    );
    return [
      if (_event == 'Kına') ...[
        ...DecorItem.kinaProducts,
      ] else if (_event == 'Düğün') ...[
        ...DecorItem.weddingProducts,
        DecorItem.goldenPanel,
      ] else if (_event == 'Söz / Nişan') ...[
        ...DecorItem.engagementProducts,
        DecorItem.goldenPanel,
      ] else if (_event == 'Bride') ...[
        ...DecorItem.brideProducts,
        DecorItem.goldenPanel,
      ] else if (_event == 'Doğum Günü') ...[
        ...DecorItem.birthdayProducts,
        DecorItem.goldenPanel,
      ] else if (_event == 'Cinsiyet Partisi') ...[
        ...DecorItem.genderRevealProducts,
        DecorItem.goldenPanel,
      ] else ...[
        ...DecorItem.sampleCurtains,
        ...DecorItem.values.where((item) => item.sampleCurtain == null),
      ],
      if (_roomBackground case final room?) ..._photoItems(room),
      ...products.map(DecorItem.catalog),
    ];
  }

  Future<void> _suggestions() async {
    final result = await Navigator.of(context)
        .push<Map<DecorItem, DecorPlacement>>(
          MaterialPageRoute(
            builder: (_) => DesignSuggestionsPage(
              placements: _controller.placements,
              alternatives: _event == null ? const [] : _availableProducts(),
              layerOrder: _controller.layerOrder,
              background: _roomBackground,
              curtainTint: _photoCurtainTint,
              roomWidth: _roomBackground?.widthCm,
              roomHeight: _roomBackground?.heightCm,
              onInspiration: widget.onSuggestionsInspiration,
              onNavigate: _navigateFromReview,
              onClear: _controller.isEmpty ? null : _clearFromSuggestions,
            ),
          ),
        );
    if (mounted && result != null) _controller.applyProposal(result);
  }

  Future<Uint8List?> _capturePreview() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;
    final boundary = _compositionKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return null;
    final image = await boundary.toImage(pixelRatio: 1.2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes == null ? null : Uint8List.sublistView(bytes);
    } finally {
      image.dispose();
    }
  }

  Future<void> _summary() async {
    try {
      final bytes = await _capturePreview();
      if (!mounted || bytes == null) return;
      final design = SavedDesign(
        id: _designId ?? _draftId,
        name: _designName.isEmpty ? (_event ?? 'Tasarım') : _designName,
        placements: _controller.placements,
        layerOrder: _controller.layerOrder,
        event: _event,
        previewPng: bytes,
      );
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DesignSummaryPage(
            design: design,
            store: _deliveryStore,
            composition: bytes,
            onNavigate: _navigateFromReview,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tasarım özeti hazırlanamadı.')),
        );
      }
    }
  }

  Future<void> _openInRoom() async {
    if (_controller.isEmpty || _openingAr) return;
    setState(() {
      _openingAr = true;
      _exportingComposition = true;
    });

    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary = _compositionKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) {
        throw StateError('Kompozisyon görüntüsü hazırlanamadı.');
      }
      final logicalSize = boundary.size;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('PNG çıktısı oluşturulamadı.');
      final pngBytes = Uint8List.sublistView(data);

      if (!mounted) return;
      setState(() {
        _exportingComposition = false;
        _openingAr = false;
      });
      final checkMeasurements = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => EvimdeGorPage(
            compositionPng: pngBytes,
            compositionAspectRatio: logicalSize.aspectRatio,
          ),
        ),
      );
      if (mounted && checkMeasurements == true) await _suggestions();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Evimde Gör hazırlanamadı: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _exportingComposition = false;
          _openingAr = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final available = _availableProducts();
    final categories = productCategories
        .where(
          (category) =>
              _event != 'Kına' ||
              category != 'Diğer' ||
              available.any((item) => _categoryOf(item) == category),
        )
        .toList();
    final category = categories.contains(_catalogCategory)
        ? _catalogCategory
        : (widget.deliveryStore != null ? 'Fon Perde' : null);
    final selected = _controller.selectedItem;
    final page = AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _editorCream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _editorCream,
        bottomNavigationBar: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(0.0, 560.0);
              final s = width / 852;
              return Center(
                heightFactor: 1,
                child: SizedBox(
                  width: width,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      17 * s,
                      13 * s,
                      16 * s,
                      14 * s,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _EditorAction(
                            label: 'Akıllı Öneriler',
                            icon: Icons.auto_awesome_outlined,
                            scale: s,
                            height: 96,
                            emphasis: true,
                            onPressed: _suggestions,
                          ),
                        ),
                        SizedBox(width: 13 * s),
                        Expanded(
                          child: _EditorAction(
                            label: 'Tasarım Özeti',
                            icon: Icons.article_outlined,
                            scale: s,
                            height: 96,
                            emphasis: true,
                            onPressed: _summary,
                          ),
                        ),
                        SizedBox(width: 13 * s),
                        Expanded(
                          child: _EditorAction(
                            label: 'Kaydet',
                            icon: Icons.save_outlined,
                            scale: s,
                            height: 96,
                            filled: true,
                            emphasis: true,
                            onPressed: _saving ? null : _saveDesign,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(0.0, 560.0);
              final s = width / 852;
              final topInset = (MediaQuery.viewPaddingOf(context).top - 58 * s)
                  .clamp(0.0, double.infinity);
              return SingleChildScrollView(
                padding: EdgeInsets.only(top: topInset, bottom: 24 * s),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _heading(context, s),
                        SizedBox(height: 41 * s),
                        _estimate(s),
                        SizedBox(height: 34 * s),
                        _scene(s),
                        SizedBox(height: 37 * s),
                        _categories(s, category, categories),
                        SizedBox(height: 39 * s),
                        _products(
                          s,
                          available
                              .where(
                                (item) =>
                                    category == null ||
                                    _categoryOf(item) == category,
                              )
                              .toList(),
                        ),
                        SizedBox(height: 31 * s),
                        Padding(
                          padding: EdgeInsets.fromLTRB(24 * s, 0, 24 * s, 0),
                          child: Column(
                            children: [
                              const Divider(height: 1, color: _editorLine),
                              SizedBox(height: 29 * s),
                              Row(
                                children: [
                                  Expanded(
                                    child: _EditorAction(
                                      label: 'Renk',
                                      icon: Icons.palette_outlined,
                                      scale: s,
                                      stacked: true,
                                      onPressed:
                                          selected == null &&
                                              !_photoCurtainSelected
                                          ? null
                                          : _color,
                                    ),
                                  ),
                                  SizedBox(width: 10 * s),
                                  Expanded(
                                    child: _EditorAction(
                                      label: 'Boyut',
                                      icon: Icons.zoom_out_map_rounded,
                                      scale: s,
                                      stacked: true,
                                      onPressed:
                                          selected == null ||
                                              selected.photoBounds != null
                                          ? null
                                          : () => _size(selected),
                                    ),
                                  ),
                                  SizedBox(width: 10 * s),
                                  Expanded(
                                    child: _EditorAction(
                                      label: 'Adet',
                                      icon: Icons.layers_outlined,
                                      scale: s,
                                      stacked: true,
                                      onPressed:
                                          selected != null &&
                                              selected.photoBounds == null
                                          ? () => _editQuantity(selected)
                                          : null,
                                    ),
                                  ),
                                  SizedBox(width: 10 * s),
                                  Expanded(
                                    child: _EditorAction(
                                      key: const Key('removeSelectedButton'),
                                      label: 'Sil',
                                      icon: Icons.delete_outline,
                                      scale: s,
                                      stacked: true,
                                      iconColor: _editorBurgundy,
                                      onPressed: selected == null
                                          ? null
                                          : _controller.removeSelected,
                                    ),
                                  ),
                                ],
                              ),
                              if (selected?.attribution != null)
                                _attribution(selected!),
                            ],
                          ),
                        ),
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
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _rememberDraft();
      },
      child: page,
    );
  }

  void _rememberDraft() => widget.onDraftChanged?.call((
    id: _draftId,
    savedId: _designId,
    name: _designName,
    event: _event,
    placements: _controller.placements,
    layerOrder: List.unmodifiable(_controller.layerOrder),
    background: _roomBackground,
    curtainTint: _photoCurtainTint,
  ));

  Widget _heading(BuildContext context, double s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 188 * s,
        child: Stack(
          children: [
            Positioned(
              top: 65 * s,
              left: 18 * s,
              width: 93 * s,
              height: 93 * s,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: _editorBurgundy,
                  size: 50 * s,
                ),
              ),
            ),
            Positioned(
              top: 57 * s,
              left: 195 * s,
              right: 195 * s,
              height: 78 * s,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'DEKORA',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 72 * s,
                    letterSpacing: 6 * s,
                    color: _editorBurgundy,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 136 * s,
              left: 327 * s,
              right: 327 * s,
              height: 34 * s,
              child: Row(
                children: [
                  Expanded(
                    child: Divider(thickness: 1.8 * s, color: _editorGold),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12 * s),
                    child: Icon(
                      Icons.spa_outlined,
                      size: 29 * s,
                      color: _editorGold,
                    ),
                  ),
                  Expanded(
                    child: Divider(thickness: 1.8 * s, color: _editorGold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 38 * s),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Organizasyonunu Tasarla',
                style: TextStyle(
                  color: _editorBurgundy,
                  fontFamily: 'serif',
                  fontSize: 47 * s,
                  fontWeight: FontWeight.w700,
                  height: 1.06,
                ),
              ),
            ),
            SizedBox(height: 16 * s),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Mekanını süsle, ürünleri seç, kendi organizasyonunu oluştur.',
                style: TextStyle(color: _editorInk, fontSize: 28 * s),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _estimate(double s) {
    final placements = _controller.placements;
    final value = _editorPriceLabel(knownTotal(placements));
    final hasUnknown = hasUnknownPrice(placements);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 21 * s),
      child: SizedBox(
        height: 80 * s,
        child: OutlinedButton(
          onPressed: _summary,
          style: OutlinedButton.styleFrom(
            backgroundColor: const Color(0xFFF8EFE4),
            foregroundColor: _editorInk,
            padding: EdgeInsets.symmetric(horizontal: 34 * s),
            side: BorderSide(color: _editorLine, width: 1.5 * s),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22 * s),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Tahmini Toplam',
                  style: TextStyle(
                    fontSize: 29 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    hasUnknown ? '$value (bilinen)' : value,
                    style: TextStyle(
                      color: _editorBurgundy,
                      fontFamily: 'serif',
                      fontSize: 40 * s,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 24 * s),
              Icon(Icons.info_outline, color: _editorGold, size: 40 * s),
            ],
          ),
        ),
      ),
    );
  }

  int? _decorDepth(DecorItem item) => switch (item.catalogSource) {
    _ when item.sampleCurtain != null => 0,
    DecorItem.led => 1,
    DecorItem.throne => 2,
    _ => switch (item.catalogCategory) {
      'Fon Perde' => 0,
      'LED' => 1,
      'Taht' => 2,
      _ => null,
    },
  };

  List<DecorItem> _editorPaintOrder() {
    final visible = _controller.layerOrder
        .where((item) => _controller.placementOf(item) != null)
        .toList();
    final decor = [
      for (var depth = 0; depth < 3; depth++)
        ...visible.where((item) => _decorDepth(item) == depth),
    ];
    // Yalnız perde, LED ve tahtın çizim sırasını değiştir. Kayıt sırası
    // ve diğer katmanların yerleri aynı kalır. 09 bu sahneyi yakalar.
    var next = 0;
    return [
      for (final item in visible)
        _decorDepth(item) == null ? item : decor[next++],
    ];
  }

  Widget _scene(double s) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 12 * s),
    child: AspectRatio(
      aspectRatio: 828 / 540,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            key: _compositionKey,
            child: ValueListenableBuilder<int>(
              valueListenable: _controller.dragRevision,
              builder: (context, _, _) => RoomPreview(
                controller: _controller,
                isolateDragUpdates: true,
                exportMode: _exportingComposition,
                paintOrder: _editorPaintOrder(),
                roomPhoto: _roomBackground?.photo,
                roomAnalysis: _roomBackground?.analysis,
                curtainTint: _photoCurtainTint,
                curtainSelected: _photoCurtainSelected,
                onCurtainTap: _exportingComposition
                    ? null
                    : () {
                        _controller.select(null);
                        setState(() => _photoCurtainSelected = true);
                      },
                roomPhotoLabel: _roomBackground?.generated == true
                    ? generatedRoomPreviewLabel
                    : null,
              ),
            ),
          ),
          if (!_controller.isEmpty && !_exportingComposition)
            Positioned(
              right: 12 * s,
              bottom: 14 * s,
              height: 68 * s,
              child: FilledButton.icon(
                key: const Key('viewInRoomButton'),
                onPressed: _openingAr ? null : _openInRoom,
                style: FilledButton.styleFrom(
                  backgroundColor: _editorCream,
                  foregroundColor: _editorBurgundy,
                  elevation: 2,
                  padding: EdgeInsets.symmetric(horizontal: 27 * s),
                  textStyle: TextStyle(
                    fontSize: 26 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: Icon(Icons.view_in_ar_outlined, size: 39 * s),
                label: const Text('Evimde Gör'),
              ),
            ),
          if (!_exportingComposition &&
              _roomBackground?.generated == false &&
              _roomBackground?.analysis.curtain != null)
            Positioned(
              top: 10 * s,
              left: 10 * s,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _editorCream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      _photoCurtainSelected
                          ? 'Perde seçildi · Renk'
                          : 'Renk için perdeye dokun',
                      style: TextStyle(
                        fontSize: 23 * s,
                        color: _editorBurgundy,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  String _categoryOf(DecorItem item) => switch (item.catalogSource) {
    _ when item.sampleCurtain != null => 'Fon Perde',
    _ when DecorItem.weddingFlowers.contains(item) => 'Çiçek',
    DecorItem.led => 'LED',
    DecorItem.throne => 'Taht',
    _ => item.catalogCategory ?? 'Diğer',
  };

  Widget _categories(double s, String? current, List<String> categories) =>
      SizedBox(
        height: 112 * s,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20 * s),
          itemCount: categories.length,
          separatorBuilder: (_, _) => SizedBox(width: 11 * s),
          itemBuilder: (context, index) {
            final category = categories[index];
            final active = (current ?? 'Fon Perde') == category;
            const icons = [
              Icons.curtains_outlined,
              Icons.local_florist_outlined,
              Icons.celebration_outlined,
              Icons.lightbulb_outline,
              Icons.chair_alt_outlined,
              Icons.view_agenda_outlined,
            ];
            return SizedBox(
              width: (index == 0 ? 194 : 144) * s,
              child: Semantics(
                selected: active,
                child: FilledButton(
                  onPressed: () => setState(() => _catalogCategory = category),
                  style: FilledButton.styleFrom(
                    foregroundColor: active ? _editorCream : _editorBurgundy,
                    backgroundColor: active ? _editorBurgundy : _editorCream,
                    padding: EdgeInsets.symmetric(horizontal: 8 * s),
                    side: BorderSide(
                      color: active ? _editorBurgundy : _editorLine,
                      width: 1.5 * s,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24 * s),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (index == 0)
                          Image.asset(
                            'assets/editor/curtain_icon.png',
                            width: 50 * s,
                            height: 46 * s,
                            color: active ? Colors.white : _editorBurgundy,
                          )
                        else
                          Icon(icons[index], size: 46 * s),
                        SizedBox(height: 6 * s),
                        Text(
                          category,
                          style: TextStyle(
                            fontSize: 26 * s,
                            fontWeight: FontWeight.w600,
                            color: active ? _editorCream : _editorInk,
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
      );

  Widget _products(double s, List<DecorItem> items) => SizedBox(
    height: 266 * s,
    child: items.isEmpty
        ? Center(
            child: Text(
              'Bu kategoride ürün yok.',
              style: TextStyle(color: _editorInk, fontSize: 25 * s),
            ),
          )
        : ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16 * s),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(width: 9 * s),
            itemBuilder: (context, index) {
              final item = items[index];
              return _CatalogCard(
                item: item,
                isAdded: _controller.quantityOf(item) > 0,
                onTap: () =>
                    item.photoBounds != null &&
                        _controller.placementOf(item) != null
                    ? _controller.select(item)
                    : _controller.toggle(item),
                scale: s,
              );
            },
          ),
  );

  Future<void> _size(DecorItem item) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: _editorCream,
        useSafeArea: true,
        builder: (context) => StatefulBuilder(
          builder: (context, update) {
            final placement = _controller.placementOf(item);
            if (placement == null) return const SizedBox.shrink();
            String measure(double? cm) => cm == null
                ? 'bilinmiyor'
                : '${cm.toStringAsFixed(cm % 1 == 0 ? 0 : 1)} cm';
            final measureTitle = item.hasEstimatedDimensions
                ? 'Tahmini ürün ölçüsü'
                : 'Katalog ölçüsü';
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item.label} · Boyut',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (item.widthCm != null || item.heightCm != null)
                    Text(
                      '$measureTitle\nGenişlik ${measure(item.widthCm)}  ·  Yükseklik ${measure(item.heightCm)}',
                      textAlign: TextAlign.center,
                    ),
                  Slider(
                    key: const Key('scaleSlider'),
                    value: placement.scale,
                    min: .6,
                    max: 1.4,
                    divisions: 16,
                    label: '%${(placement.scale * 100).round()}',
                    onChangeStart: (_) => _controller.beginInteraction(item),
                    onChanged: (value) =>
                        update(() => _controller.scaleTo(item, value)),
                    onChangeEnd: (_) => _controller.endInteraction(),
                  ),
                  const Text(
                    'Kaydırıcı, dekorun sahnedeki görsel ölçeğini ayarlar.',
                  ),
                ],
              ),
            );
          },
        ),
      ).whenComplete(() {
        if (mounted) _controller.endInteraction();
      });

  Future<void> _editQuantity(DecorItem item) async {
    final product = item.product;
    var stock = product?.stock;
    if (product != null) {
      for (final current in widget.products) {
        if (current.id == product.id) {
          stock = current.available ? current.stock : 0;
          break;
        }
      }
    }
    final stockLimit = stock ?? 999;
    await showDialog<void>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final quantity = _controller.quantityOf(item);
          return AlertDialog(
            title: const Text('Adet'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.label, textAlign: TextAlign.center),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Adedi azalt',
                      onPressed: quantity <= 1
                          ? null
                          : () => _controller.setQuantity(
                              item,
                              quantity - 1,
                              stockLimit: stockLimit,
                            ),
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$quantity', key: const Key('detailQuantity')),
                    IconButton(
                      tooltip: 'Adedi artır',
                      onPressed: quantity == 0 || quantity >= stockLimit
                          ? null
                          : () => _controller.setQuantity(
                              item,
                              quantity + 1,
                              stockLimit: stockLimit,
                            ),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                if (stock != null && quantity >= stockLimit)
                  Text(
                    quantity > stockLimit
                        ? 'Yetersiz stok. Katalogda $stockLimit adet var.'
                        : 'Stok sınırına ulaşıldı ($stockLimit adet).',
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Bitti'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _attribution(DecorItem item) {
    final attribution = item.attribution!;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        '${attribution.author} · ${attribution.license}\n'
        '${attribution.sourceUrl}\n${attribution.licenseUrl}\n'
        '${attribution.changes}',
        key: const Key('decorAttribution'),
        style: const TextStyle(fontSize: 11, color: _editorInk),
      ),
    );
  }
}

const _editorCream = Color(0xFFFAF5EC);
const _editorBurgundy = Color(0xFF74162C);
const _editorGold = Color(0xFFB8883C);
const _editorInk = Color(0xFF2D2926);
const _editorLine = Color(0xFFE9DECE);

class _EditorAction extends StatelessWidget {
  const _EditorAction({
    required this.label,
    required this.icon,
    required this.scale,
    required this.onPressed,
    this.height = 84,
    this.filled = false,
    this.emphasis = false,
    this.stacked = false,
    this.iconColor = _editorGold,
    super.key,
  });

  final String label;
  final IconData icon;
  final double scale;
  final double height;
  final bool filled;
  final bool emphasis;
  final bool stacked;
  final Color iconColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final foreground = filled
        ? _editorCream
        : emphasis || stacked
        ? _editorBurgundy
        : _editorInk;
    final content = [
      Icon(
        icon,
        size: (stacked ? 37 : 45) * s,
        color: onPressed == null
            ? null
            : emphasis || stacked
            ? foreground
            : iconColor,
      ),
      SizedBox(width: stacked ? 0 : 21 * s, height: stacked ? 5 * s : 0),
      Text(
        label,
        style: TextStyle(
          fontSize: (emphasis ? 31 : 28) * s,
          fontWeight: FontWeight.w700,
        ),
      ),
    ];
    final child = FittedBox(
      fit: BoxFit.scaleDown,
      child: stacked
          ? Column(mainAxisSize: MainAxisSize.min, children: content)
          : Row(mainAxisSize: MainAxisSize.min, children: content),
    );
    final corners = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(21 * s),
    );
    return SizedBox(
      height: height * s,
      child: filled
          ? FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                foregroundColor: foreground,
                backgroundColor: _editorBurgundy,
                shape: corners,
                padding: EdgeInsets.symmetric(horizontal: 12 * s),
              ),
              child: child,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: foreground,
                padding: EdgeInsets.symmetric(horizontal: 12 * s),
                side: BorderSide(
                  color: emphasis ? _editorBurgundy : _editorLine,
                  width: 1.8 * s,
                ),
                shape: corners,
              ),
              child: child,
            ),
    );
  }
}

String _editorPriceLabel(int cents) =>
    priceLabel(cents)
        .replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+(?:,| TL))'), (_) => '.');

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.item,
    required this.isAdded,
    required this.onTap,
    required this.scale,
  });

  final DecorItem item;
  final bool isAdded;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final product = item.product;
    final sample = item.sampleCurtain;
    final unitPrice = item.unitPrice;
    final price = unitPrice == null
        ? 'Fiyat bilinmiyor'
        : item.hasEstimatedPrice
        ? 'Tahmini ${_editorPriceLabel(unitPrice)}'
        : sample == null
        ? priceLabel(unitPrice)
        : _editorPriceLabel(unitPrice);
    final Widget picture;
    if (sample != null) {
      picture = Image.asset(sample.thumbnail, fit: BoxFit.cover);
    } else if (product != null) {
      picture = Image.memory(product.png, fit: BoxFit.contain, cacheWidth: 280);
    } else if (item.cutoutPng case final png?) {
      picture = Image.memory(png, fit: BoxFit.contain, cacheWidth: 280);
    } else if (item.assetPath case final path?) {
      picture = Image.asset(path, fit: BoxFit.contain, cacheWidth: 280);
    } else {
      picture = Icon(item.icon, size: 73 * s, color: _editorBurgundy);
    }
    final borderRadius = BorderRadius.circular(19 * s);
    return SizedBox(
      width: 198.25 * s,
      child: Semantics(
        label: '${item.label}, $price',
        selected: isAdded,
        button: true,
        child: Material(
          color: _editorCream,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(
              color: isAdded ? _editorBurgundy : _editorLine,
              width: (isAdded ? 3.4 : 1.6) * s,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(7 * s),
                    child: SizedBox(
                      width: double.infinity,
                      height: 194 * s,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13 * s),
                        child: ColoredBox(
                          color: const Color(0xFFF3EBDE),
                          child: Center(child: SizedBox.expand(child: picture)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7 * s),
                      child: ExcludeSemantics(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (sample == null)
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    color: _editorInk,
                                    fontSize: 20 * s,
                                    fontWeight: FontWeight.w600,
                                    height: 1.05,
                                  ),
                                ),
                              Text(
                                price,
                                style: TextStyle(
                                  color: _editorInk,
                                  fontSize:
                                      (sample != null
                                          ? 26
                                          : unitPrice == null
                                          ? 18
                                          : 23) *
                                      s,
                                  fontWeight: unitPrice == null
                                      ? FontWeight.w400
                                      : FontWeight.w700,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (isAdded)
                Positioned(
                  top: 10 * s,
                  right: 10 * s,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _editorBurgundy,
                      border: Border.all(color: _editorCream, width: 2 * s),
                    ),
                    child: SizedBox.square(
                      dimension: 44 * s,
                      child: Icon(
                        Icons.check_rounded,
                        color: _editorCream,
                        size: 35 * s,
                      ),
                    ),
                  ),
                ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: Key('catalog-${item.name}'),
                  onTap: onTap,
                  borderRadius: borderRadius,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
