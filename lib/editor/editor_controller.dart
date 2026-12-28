import 'package:flutter/foundation.dart';

import 'decor_item.dart';

@immutable
class DecorPlacement {
  const DecorPlacement({
    required this.x,
    required this.y,
    this.scale = 1,
    this.tint,
    this.opacity = 1,
    this.quantity = 1,
  });

  final double x;
  final double y;
  final double scale;
  final int? tint;
  final double opacity;
  final int quantity;

  DecorPlacement copyWith({
    double? x,
    double? y,
    double? scale,
    int? tint,
    bool clearTint = false,
    double? opacity,
    int? quantity,
  }) {
    return DecorPlacement(
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      tint: clearTint ? null : tint ?? this.tint,
      opacity: opacity ?? this.opacity,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DecorPlacement &&
        other.x == x &&
        other.y == y &&
        other.scale == scale &&
        other.tint == tint &&
        other.opacity == opacity &&
        other.quantity == quantity;
  }

  @override
  int get hashCode => Object.hash(x, y, scale, tint, opacity, quantity);
}

/// Place extra copies around the source. Keep every center distinct even
/// when many copies must share a small scene.
DecorPlacement _offsetCopy(
  DecorPlacement source,
  Iterable<DecorPlacement> occupied,
  int sequence,
) {
  final centers = {
    for (final placement in occupied) (placement.x, placement.y),
  };
  const directions = [
    (1, 0),
    (-1, 0),
    (0, 1),
    (0, -1),
    (1, 1),
    (-1, -1),
    (1, -1),
    (-1, 1),
  ];
  for (var ring = 1; ring <= 5; ring++) {
    for (final (dx, dy) in directions) {
      final x = (source.x + dx * ring * .07).clamp(.16, .84);
      final y = (source.y + dy * ring * .06).clamp(.16, .84);
      if (!centers.contains((x, y))) {
        return source.copyWith(x: x, y: y, quantity: 1);
      }
    }
  }
  for (var i = sequence; ; i++) {
    final x = .22 + ((i * 137) % 997) / 2000;
    final y = .24 + ((i * 199) % 991) / 2000;
    if (!centers.contains((x, y))) {
      return source.copyWith(x: x, y: y, quantity: 1);
    }
  }
}

/// Legacy records counted extra units without separate transforms.
({Map<DecorItem, DecorPlacement> placements, List<DecorItem> order})
expandLegacyQuantities(
  Map<DecorItem, DecorPlacement> placements,
  List<DecorItem> order,
) {
  if (!placements.values.any((placement) => placement.quantity > 1)) {
    return (placements: placements, order: order);
  }
  final expanded = <DecorItem, DecorPlacement>{
    for (final entry in placements.entries)
      entry.key: entry.value.copyWith(quantity: 1),
  };
  final ordered = <DecorItem>[];
  final reserved = {...order, ...placements.keys};
  var sequence = 0;
  for (final item in {...order, ...placements.keys}) {
    ordered.add(item);
    final placement = placements[item];
    if (placement == null) continue;
    for (var i = 1; i < placement.quantity; i++) {
      DecorItem copy;
      do {
        copy = item.asInstance('${++sequence}');
      } while (!reserved.add(copy));
      expanded[copy] = _offsetCopy(placement, expanded.values, sequence);
      ordered.add(copy);
    }
  }
  return (placements: expanded, order: ordered);
}

class EditorSnapshot {
  EditorSnapshot(Map<DecorItem, DecorPlacement> placements)
    : placements = Map.unmodifiable(placements);

  final Map<DecorItem, DecorPlacement> placements;
}

class EditorController extends ChangeNotifier {
  final Map<DecorItem, DecorPlacement> _placements = {};
  final List<EditorSnapshot> _undoStack = [];
  EditorSnapshot? _interactionStart;
  final _dragRevision = ValueNotifier<int>(0);
  ValueListenable<int> get dragRevision => _dragRevision;

  @override
  void dispose() {
    _dragRevision.dispose();
    super.dispose();
  }

  DecorItem? _selectedItem;
  int _instanceSequence = 0;
  List<DecorItem> _layerOrder = List.of(DecorItem.values);

  List<DecorItem> get layerOrder => List.unmodifiable(_layerOrder);

  void openDesign(
    Map<DecorItem, DecorPlacement> placements,
    List<DecorItem> order,
  ) {
    final restored = expandLegacyQuantities(placements, order);
    _placements
      ..clear()
      ..addAll(restored.placements);
    _layerOrder = [
      ...restored.order,
      ...DecorItem.values.where((item) => !restored.order.contains(item)),
    ];
    _undoStack.clear();
    _interactionStart = null;
    _selectedItem = null;
    notifyListeners();
  }

  Map<DecorItem, DecorPlacement> get placements =>
      Map.unmodifiable(_placements);
  Set<DecorItem> get selectedItems => _placements.keys.toSet();
  DecorItem? get selectedItem => _selectedItem;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get isEmpty => _placements.isEmpty;

  DecorPlacement? placementOf(DecorItem item) => _placements[item];

  Iterable<DecorItem> instancesOf(DecorItem item) => _layerOrder.where(
    (placed) =>
        placed.catalogSource == item.catalogSource &&
        _placements.containsKey(placed),
  );

  int quantityOf(DecorItem item) => instancesOf(item).length;

  static DecorPlacement defaultPlacement(DecorItem item) {
    if (item.photoBounds case final bounds?) {
      return DecorPlacement(x: bounds.center.dx, y: bounds.center.dy);
    }
    return switch (item) {
      _ when item.sampleCurtain != null || item.assetCategory == 'Fon Perde' =>
        const DecorPlacement(x: 0.5, y: 0.3),
      _ when item.assetCategory == 'LED' => const DecorPlacement(
        x: 0.5,
        y: 0.48,
      ),
      _ when item.assetCategory == 'Taht' => const DecorPlacement(
        x: 0.5,
        y: 0.77,
      ),
      DecorItem.led => const DecorPlacement(x: 0.5, y: 0.48),
      DecorItem.throne => const DecorPlacement(x: 0.5, y: 0.77),
      DecorItem.goldenPanel => const DecorPlacement(x: 0.79, y: 0.5),
      _ => const DecorPlacement(x: 0.5, y: 0.65),
    };
  }

  void attachPhotoCutouts(String analysisId, List<DecorItem> items) {
    final keep = items.toSet();
    bool outdated(DecorItem item) =>
        item.sourceAnalysisId != null &&
        (item.sourceAnalysisId != analysisId || !keep.contains(item));
    _placements.removeWhere((item, _) => outdated(item));
    _layerOrder.removeWhere(outdated);
    // Önceki fotoğrafa bağlı katmanlar geri alma ile yeni fotoğrafa taşınamaz.
    for (var i = 0; i < _undoStack.length; i++) {
      _undoStack[i] = EditorSnapshot({
        for (final entry in _undoStack[i].placements.entries)
          if (!outdated(entry.key)) entry.key: entry.value,
      });
    }
    _interactionStart = null;
    for (final item in items) {
      if (!_layerOrder.contains(item)) _layerOrder.add(item);
      _placements.putIfAbsent(item, () => defaultPlacement(item));
    }
    _selectedItem = items.isEmpty
        ? (_placements.containsKey(_selectedItem) ? _selectedItem : null)
        : items.last;
    notifyListeners();
  }

  void toggle(DecorItem item) {
    final copies = instancesOf(item).toList();
    if (copies.isNotEmpty) {
      final selected = _selectedItem;
      final removed = selected != null && copies.contains(selected)
          ? selected
          : copies.last;
      _recordUndo();
      _placements.remove(removed);
      if (_selectedItem == removed) _selectedItem = null;
    } else {
      _recordUndo();
      final index = _layerOrder.indexOf(item);
      if (index == -1) {
        _layerOrder.add(item);
      } else {
        _layerOrder[index] = item;
      }
      _placements[item] = defaultPlacement(item);
      _selectedItem = item;
    }
    notifyListeners();
  }

  void personalize(
    DecorItem item, {
    required int? tint,
    required double opacity,
  }) {
    final current = _placements[item];
    if (current == null) return;
    final next = current.copyWith(
      tint: tint,
      clearTint: tint == null,
      opacity: opacity.clamp(0, 1),
    );
    if (next == current) return;
    _recordUndo();
    _placements[item] = next;
    notifyListeners();
  }

  void setQuantity(DecorItem item, int value, {int? stockLimit}) {
    final copies = instancesOf(item).toList();
    if (copies.isEmpty ||
        item.photoBounds != null ||
        value < 1 ||
        value > 999 ||
        value == copies.length) {
      return;
    }
    final limit = stockLimit ?? item.product?.stock ?? 999;
    if (value > copies.length && value > limit) return;
    _recordUndo();
    if (value > copies.length) {
      final source = _placements[item] ?? _placements[copies.last]!;
      for (var i = copies.length; i < value; i++) {
        DecorItem copy;
        do {
          copy = item.asInstance('${++_instanceSequence}');
        } while (_layerOrder.contains(copy));
        _placements[copy] = _offsetCopy(
          source,
          _placements.values,
          _instanceSequence,
        );
        _layerOrder.add(copy);
      }
    } else {
      // Preserve the instance through which the quantity dialog was opened.
      final keep = _placements.containsKey(item) ? item : copies.first;
      for (final copy
          in copies.reversed
              .where((copy) => copy != keep)
              .take(copies.length - value)) {
        _placements.remove(copy);
      }
      if (!_placements.containsKey(_selectedItem)) _selectedItem = keep;
    }
    notifyListeners();
  }

  void applyProposal(Map<DecorItem, DecorPlacement> proposal) {
    final restored = expandLegacyQuantities(
      proposal,
      {...proposal.keys, ..._layerOrder}.toList(),
    );
    if (mapEquals(_placements, restored.placements)) return;
    _recordUndo();
    _placements
      ..clear()
      ..addAll(restored.placements);
    _layerOrder = restored.order;
    if (!_placements.containsKey(_selectedItem)) _selectedItem = null;
    notifyListeners();
  }

  void select(DecorItem? item) {
    if (_selectedItem == item ||
        (item != null && !_placements.containsKey(item))) {
      return;
    }
    _selectedItem = item;
    notifyListeners();
  }

  void removeSelected() {
    final item = _selectedItem;
    if (item == null) return;
    _recordUndo();
    _placements.remove(item);
    _selectedItem = null;
    notifyListeners();
  }

  void clear() {
    if (_placements.isEmpty) return;
    _recordUndo();
    _placements.clear();
    _selectedItem = null;
    notifyListeners();
  }

  void beginInteraction(DecorItem item) {
    select(item);
    _interactionStart ??= EditorSnapshot(_placements);
  }

  void moveTo(
    DecorItem item, {
    required double x,
    required double y,
    bool sceneOnly = false,
  }) {
    final current = _placements[item];
    if (current == null) return;
    if (current.x == x && current.y == y) return;
    _placements[item] = current.copyWith(x: x, y: y);
    if (sceneOnly && _interactionStart != null) {
      _dragRevision.value++;
    } else {
      notifyListeners();
    }
  }

  void scaleTo(DecorItem item, double scale) {
    final current = _placements[item];
    if (current == null) return;
    _placements[item] = current.copyWith(scale: scale.clamp(0.6, 1.4));
    notifyListeners();
  }

  void endInteraction() {
    final start = _interactionStart;
    _interactionStart = null;
    if (start == null || mapEquals(start.placements, _placements)) return;
    _undoStack.add(start);
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    final previous = _undoStack.removeLast();
    _placements
      ..clear()
      ..addAll(previous.placements);
    if (_selectedItem != null && !_placements.containsKey(_selectedItem)) {
      _selectedItem = null;
    }
    notifyListeners();
  }

  void _recordUndo() {
    _interactionStart = null;
    _undoStack.add(EditorSnapshot(_placements));
  }
}
