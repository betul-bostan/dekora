import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'room_analysis_client.dart';

class GuidedCutoutDialog extends StatefulWidget {
  const GuidedCutoutDialog({
    required this.photo,
    required this.aspectRatio,
    this.source,
    this.curtain = false,
    required this.serviceBase,
    this.initialBox,
    super.key,
  });

  final Uint8List photo;
  final double aspectRatio;
  final Uint8List? source;
  final bool curtain;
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
        widget.source ?? widget.photo,
        curtain: widget.curtain,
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

  Widget _drawingArea(Size size) {
    Offset point(Offset local) => Offset(
      (local.dx / size.width).clamp(0.0, 1.0),
      (local.dy / size.height).clamp(0.0, 1.0),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: _busy || _boxes.length >= 5
          ? null
          : (details) => _start = point(details.localPosition),
      onPanUpdate: (details) {
        if (_start case final start?) {
          setState(
            () =>
                _active = Rect.fromPoints(start, point(details.localPosition)),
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
          Image.memory(widget.photo, fit: BoxFit.fill),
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
  }

  @override
  Widget build(BuildContext context) {
    final available = MediaQuery.sizeOf(context);
    final width = (available.width - 72).clamp(1.0, 420.0);
    final height = (width / widget.aspectRatio).clamp(
      1.0,
      available.height * .27,
    );
    final photoWidth = height * widget.aspectRatio;
    return AlertDialog(
      title: const Text('Parçayı Seç'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Nesnenin görünen bölgelerine bir veya birkaç kutu çiz.',
            ),
            SizedBox(
              width: photoWidth,
              height: height,
              child: _drawingArea(Size(photoWidth, height)),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_preview != null || _error != null)
              Flexible(
                child: SingleChildScrollView(
                  child: _preview != null
                      ? ColoredBox(
                          color: const Color(0xffe4d8cd),
                          child: Image.memory(
                            _preview!.png,
                            height: available.height * .14,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Text(_error!),
                ),
              ),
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
                  child: const Text('SAM ile Kesiti Bul'),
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
}
