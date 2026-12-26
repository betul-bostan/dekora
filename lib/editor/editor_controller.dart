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
  List<DecorItem> _layerOrder = List.of(DecorItem.values);

  List<DecorItem> get layerOrder => List.unmodifiable(_layerOrder);

  void openDesign(
    Map<DecorItem, DecorPlacement> placements,
    List<DecorItem> order,
  ) {
    _placements
      ..clear()
      ..addAll(placements);
    _layerOrder = [
      ...order,
      ...DecorItem.values.where((item) => !order.contains(item)),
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
    _recordUndo();
    if (_placements.containsKey(item)) {
      _placements.remove(item);
      if (_selectedItem == item) _selectedItem = null;
    } else {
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

  void setQuantity(DecorItem item, int value) {
    final current = _placements[item];
    if (current == null ||
        value < 1 ||
        value > 999 ||
        value == current.quantity) {
      return;
    }
    _recordUndo();
    _placements[item] = current.copyWith(quantity: value);
    notifyListeners();
  }

  void applyProposal(Map<DecorItem, DecorPlacement> proposal) {
    if (mapEquals(_placements, proposal)) return;
    _recordUndo();
    _placements
      ..clear()
      ..addAll(proposal);
    _layerOrder = {...proposal.keys, ..._layerOrder}.toList();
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
