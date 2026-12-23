import 'package:flutter/material.dart';

import 'room_analysis_client.dart';

class GuidedCutoutDialog extends StatefulWidget {
  const GuidedCutoutDialog({
    required this.analysis,
    required this.serviceBase,
    this.initialBox,
    super.key,
  });

  final RoomAnalysis analysis;
  final Uri serviceBase;
  final Rect? initialBox;

  @override
  State<GuidedCutoutDialog> createState() => _GuidedCutoutDialogState();
}

class _GuidedCutoutDialogState extends State<GuidedCutoutDialog> {
  late final _boxes = <Rect>[?widget.initialBox];
  Offset? _start;
  Rect? _active;
  RoomCutout? _preview;
  String? _error;
  bool _busy = false;

  Future<void> _extract() async {
    setState(() {
      _busy = true;
      _preview = null;
      _error = null;
    });
    try {
      // Normalize kutular, modelin yeniden boyutlandırdığı fotoğrafta da
      // aynı görünür bölgeyi işaretler.
      final result = await extractPhotoParts(
        widget.serviceBase,
        widget.analysis.photo,
        boxes: _boxes,
      );
      final rows = result['candidates'] as List;
      if (!mounted) return;
      setState(() {
        if (rows.isEmpty) {
          _error =
              'Bu alanlardan güvenilir kesit çıkmadı. Kutuları yeniden çiz.';
        } else {
          _preview = RoomCutout.fromJson(rows.first as Map<String, dynamic>);
        }
      });
    } on RoomAnalysisException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FormatException {
      if (mounted) setState(() => _error = 'Kesit yanıtı okunamadı.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Parçayı Seç'),
    scrollable: true,
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nesnenin çevresine kutu çiz. Ayrı görünen yan ve alt parçalar için ek kutular çiz.',
          ),
          AspectRatio(
            aspectRatio: widget.analysis.size.aspectRatio,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                Offset point(Offset local) => Offset(
                  (local.dx / size.width).clamp(0.0, 1.0),
                  (local.dy / size.height).clamp(0.0, 1.0),
                );
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _busy || _boxes.length >= 5
                      ? null
                      : (details) => _start = point(details.localPosition),
                  onPanUpdate: (details) {
                    if (_start case final start?) {
                      setState(
                        () => _active = Rect.fromPoints(
                          start,
                          point(details.localPosition),
                        ),
                      );
                    }
                  },
                  onPanEnd: (_) => setState(() {
                    if (_active case final box?
                        when box.width >= .02 && box.height >= .02) {
                      _boxes.add(box);
                      _preview = null;
                      _error = null;
                    }
                    _active = null;
                    _start = null;
                  }),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(widget.analysis.photo, fit: BoxFit.fill),
                      for (final box in [..._boxes, ?_active])
                        Positioned.fromRect(
                          rect: Rect.fromLTWH(
                            box.left * size.width,
                            box.top * size.height,
                            box.width * size.width,
                            box.height * size.height,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.amber, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_preview case final cutout?)
            Image.memory(cutout.png, height: 112, fit: BoxFit.contain),
          if (_busy) const LinearProgressIndicator(),
          if (_error case final error?) Text(error),
          Wrap(
            children: [
              TextButton(
                onPressed: _busy || _boxes.isEmpty
                    ? null
                    : () => setState(() {
                        _boxes.clear();
                        _preview = null;
                        _error = null;
                      }),
                child: const Text('Kutuları Temizle'),
              ),
              TextButton(
                onPressed: _busy || _boxes.isEmpty ? null : _extract,
                child: const Text('Kesiti Önizle'),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: _preview == null
            ? null
            : () => Navigator.pop(context, _preview),
        child: const Text('Kesiti Kullan'),
      ),
    ],
  );
}
