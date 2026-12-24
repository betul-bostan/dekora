import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'room_analysis_client.dart';

class GuidedCutoutDialog extends StatefulWidget {
  const GuidedCutoutDialog({
    required this.photo,
    required this.aspectRatio,
    this.source,
    this.analysisId,
    this.curtain = false,
    required this.serviceBase,
    this.initialBox,
    super.key,
  });

  final Uint8List photo;
  final double aspectRatio;
  final Uint8List? source;
  final String? analysisId;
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
        analysisId: widget.analysisId,
        boxes: _boxes,
      );
      final rows = result['candidates'];
      if (rows is! List) throw const FormatException();
      if (rows.isEmpty) {
        if (mounted) {
          setState(
            () => _error =
                'Bu alanlardan güvenilir kesit çıkmadı. Kutuları yeniden çiz.',
          );
        }
        return;
      }
      final parsed = RoomCutout.fromJson(rows.first as Map<String, dynamic>);
      if (!RegExp(r'^[a-f0-9]{12}-[a-f0-9]{16}$').hasMatch(parsed.id) ||
          ![
            parsed.bounds.left,
            parsed.bounds.top,
            parsed.bounds.right,
            parsed.bounds.bottom,
          ].every((v) => v.isFinite && v >= 0 && v <= 1) ||
          parsed.bounds.isEmpty ||
          !await _hasCutoutAlpha(parsed.png)) {
        throw const FormatException();
      }
      if (mounted) setState(() => _preview = parsed);
    } on RoomAnalysisException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = 'Kesitin koordinatları veya şeffaflık maskesi geçersiz.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _hasCutoutAlpha(Uint8List png) async {
    final codec = await ui.instantiateImageCodec(png);
    try {
      final frame = (await codec.getNextFrame()).image;
      try {
        final rgba = await frame.toByteData();
        if (rgba == null) return false;
        var transparent = false;
        var visible = false;
        for (var i = 3; i < rgba.lengthInBytes; i += 4) {
          final alpha = rgba.getUint8(i);
          transparent |= alpha == 0;
          visible |= alpha >= 160;
          if (transparent && visible) return true;
        }
        return false;
      } finally {
        frame.dispose();
      }
    } finally {
      codec.dispose();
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
