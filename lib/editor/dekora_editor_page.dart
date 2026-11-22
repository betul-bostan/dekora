import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/dekora_app.dart';
import '../ar_experiment/evimde_gor_page.dart';
import 'decor_item.dart';
import 'design_store.dart';
import 'editor_controller.dart';
import 'room_preview.dart';
import 'saved_designs_page.dart';

class DekoraEditorPage extends StatefulWidget {
  const DekoraEditorPage({this.designStore, super.key});
  final DesignStore? designStore;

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

  @override
  void initState() {
    super.initState();
    _controller = EditorController()..addListener(_refresh);
    _designStore = widget.designStore ?? DesignStore();
  }

  void _refresh() => setState(() {});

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
    final id = _designId ?? DateTime.now().microsecondsSinceEpoch.toString();
    final design = SavedDesign(
      id: id,
      name: enteredName,
      placements: _controller.placements,
      layerOrder: _controller.layerOrder,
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

  Future<void> _openSavedDesigns() async {
    final design = await Navigator.of(context).push<SavedDesign>(
      MaterialPageRoute(builder: (_) => SavedDesignsPage(store: _designStore)),
    );
    if (!mounted || design == null) return;
    if (!_controller.isEmpty || _controller.canUndo) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Kayıtlı tasarım açılsın mı?'),
          content: const Text(
            'Mevcut düzen kayıtlı tasarımla değiştirilecek. Kaydedilmemiş değişiklikler ve geri alma geçmişi bırakılacak.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tasarımı Aç'),
            ),
          ],
        ),
      );
      if (!mounted || replace != true) return;
    }
    _designId = design.id;
    _designName = design.name;
    _controller.openDesign(design.placements, design.layerOrder);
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
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => EvimdeGorPage(
            compositionPng: pngBytes,
            compositionAspectRatio: logicalSize.aspectRatio,
          ),
        ),
      );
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
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DEKORA',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.8),
            ),
            Text(
              'Tasarım alanı',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            key: const Key('designMenu'),
            tooltip: 'Tasarım işlemleri',
            enabled: !_saving,
            icon: const Icon(Icons.folder_outlined),
            onSelected: (value) {
              if (value == 'save') _saveDesign();
              if (value == 'open') _openSavedDesigns();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'save', child: Text('Tasarımı Kaydet')),
              PopupMenuItem(value: 'open', child: Text('Kayıtlı Tasarımlar')),
            ],
          ),
          IconButton(
            key: const Key('undoButton'),
            onPressed: _controller.canUndo ? _controller.undo : null,
            tooltip: 'Geri al',
            icon: const Icon(Icons.undo),
          ),
          TextButton.icon(
            key: const Key('clearButton'),
            onPressed: _controller.isEmpty ? null : _controller.clear,
            icon: const Icon(Icons.delete_sweep_outlined, size: 20),
            label: const Text('Temizle'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final previewHeight = (constraints.maxHeight * 0.54).clamp(
              220.0,
              400.0,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: SizedBox(
                    height: previewHeight,
                    child: RepaintBoundary(
                      key: _compositionKey,
                      child: RoomPreview(
                        controller: _controller,
                        exportMode: _exportingComposition,
                      ),
                    ),
                  ),
                ),
                if (!_controller.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: FilledButton.icon(
                      key: const Key('viewInRoomButton'),
                      onPressed: _openingAr ? null : _openInRoom,
                      icon: _openingAr
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.view_in_ar),
                      label: Text(
                        _openingAr ? 'Kompozisyon hazırlanıyor…' : 'Evimde Gör',
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Expanded(child: DecorCatalog(controller: _controller)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class DecorCatalog extends StatelessWidget {
  const DecorCatalog({required this.controller, super.key});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final selected = controller.selectedItem;
    final placement = selected == null
        ? null
        : controller.placementOf(selected);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selected != null && placement != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${selected.label} seçili',
                      key: const Key('selectedItemLabel'),
                      style: const TextStyle(
                        color: DekoraApp.burgundy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('removeSelectedButton'),
                    onPressed: controller.removeSelected,
                    tooltip: 'Seçili dekoru kaldır',
                    icon: const Icon(Icons.delete_outline),
                    color: DekoraApp.burgundy,
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.photo_size_select_large, size: 18),
                  Expanded(
                    child: Slider(
                      key: const Key('scaleSlider'),
                      value: placement.scale,
                      min: 0.6,
                      max: 1.4,
                      divisions: 16,
                      label: '${(placement.scale * 100).round()}%',
                      onChangeStart: (_) =>
                          controller.beginInteraction(selected),
                      onChanged: (value) => controller.scaleTo(selected, value),
                      onChangeEnd: (_) => controller.endInteraction(),
                    ),
                  ),
                ],
              ),
              const Text(
                'Boyut görsel ölçektir; gerçek santimetre ölçüsü değildir.',
                style: TextStyle(fontSize: 11, color: Color(0xFF756B63)),
              ),
              if (selected.attribution case final attribution?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${attribution.author} · ${attribution.license}\n'
                    '${attribution.sourceUrl}\n${attribution.licenseUrl}\n'
                    '${attribution.changes}',
                    key: const Key('decorAttribution'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF756B63),
                    ),
                  ),
                ),
              const Divider(height: 22),
            ],
            Text(
              'Dekor kataloğu',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: DekoraApp.burgundy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final item in DecorItem.values) ...[
                  Expanded(
                    child: _CatalogCard(
                      item: item,
                      isAdded: controller.selectedItems.contains(item),
                      onTap: () => controller.toggle(item),
                    ),
                  ),
                  if (item != DecorItem.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Perde, LED ve taht temsili çizimlerdir. Altın pano gerçek '
              'fotoğraftan ayrılmış deney kesitidir.',
              style: TextStyle(fontSize: 11, color: Color(0xFF756B63)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.item,
    required this.isAdded,
    required this.onTap,
  });

  final DecorItem item;
  final bool isAdded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isAdded,
      label: '${item.label} ${isAdded ? 'kaldır' : 'ekle'}',
      child: Material(
        color: isAdded ? DekoraApp.burgundy : const Color(0xFFFBF7F1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('catalog-${item.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Column(
              children: [
                Icon(
                  item.icon,
                  color: isAdded ? Colors.white : DekoraApp.burgundy,
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isAdded ? Colors.white : const Color(0xFF382D2A),
                    fontWeight: FontWeight.w600,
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
