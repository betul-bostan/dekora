import 'package:flutter/material.dart';

import '../app/dekora_app.dart';
import 'decor_item.dart';
import 'room_preview.dart';

class DekoraEditorPage extends StatefulWidget {
  const DekoraEditorPage({super.key});

  @override
  State<DekoraEditorPage> createState() => _DekoraEditorPageState();
}

class _DekoraEditorPageState extends State<DekoraEditorPage> {
  final Set<DecorItem> _selectedItems = <DecorItem>{};

  void _toggle(DecorItem item) {
    setState(() {
      if (!_selectedItems.add(item)) _selectedItems.remove(item);
    });
  }

  void _clear() => setState(_selectedItems.clear);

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
          TextButton.icon(
            key: const Key('clearButton'),
            onPressed: _selectedItems.isEmpty ? null : _clear,
            icon: const Icon(Icons.delete_sweep_outlined, size: 20),
            label: const Text('Temizle'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final previewHeight = (constraints.maxHeight * 0.56).clamp(
              230.0,
              410.0,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: SizedBox(
                    height: previewHeight,
                    child: RoomPreview(selectedItems: _selectedItems),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: DecorCatalog(
                    selectedItems: _selectedItems,
                    onToggle: _toggle,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class DecorCatalog extends StatelessWidget {
  const DecorCatalog({
    required this.selectedItems,
    required this.onToggle,
    super.key,
  });

  final Set<DecorItem> selectedItems;
  final ValueChanged<DecorItem> onToggle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dekor kataloğu',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: DekoraApp.burgundy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Eklemek veya kaldırmak için ürüne dokun.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final item in DecorItem.values) ...[
                  Expanded(
                    child: _CatalogCard(
                      item: item,
                      isSelected: selectedItems.contains(item),
                      onTap: () => onToggle(item),
                    ),
                  ),
                  if (item != DecorItem.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Bu prototipte dekorlar kodla çizilmiş temsili görsellerdir.',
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
    required this.isSelected,
    required this.onTap,
  });

  final DecorItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${item.label} ${isSelected ? 'kaldır' : 'ekle'}',
      child: Material(
        color: isSelected ? DekoraApp.burgundy : const Color(0xFFFBF7F1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('catalog-${item.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Icon(
                  item.icon,
                  color: isSelected ? Colors.white : DekoraApp.burgundy,
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF382D2A),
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
