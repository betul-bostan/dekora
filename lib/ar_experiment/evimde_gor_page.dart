import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

import 'baseline_panel.dart';

enum _ArPageState { ready, checking, permissionDenied, unsupported, ar }

class EvimdeGorPage extends StatefulWidget {
  const EvimdeGorPage({
    required this.compositionPng,
    required this.compositionAspectRatio,
    super.key,
  });

  final Uint8List compositionPng;
  final double compositionAspectRatio;

  @override
  State<EvimdeGorPage> createState() => _EvimdeGorPageState();
}

class _EvimdeGorPageState extends State<EvimdeGorPage> {
  static const _availability = MethodChannel('dekora/arcore_availability');
  static const _paths = MethodChannel('dekora/app_paths');
  MethodChannel _placementChannel(int id) =>
      MethodChannel('dekora/ar_placement_$id');
  static const _cream = Color(0xfffaf3eb);
  static const _burgundy = Color(0xff74162b);
  static const _gold = Color(0xffb48746);
  static const _ink = Color(0xff484544);
  static const _searching =
      'Zemini görmek için telefonu yavaşça hareket ettirin. Mavi zemine dokunun.';

  _ArPageState _state = _ArPageState.ready;
  String _message = 'Kamerayı açıp dekoru zemine yerleştir.';
  Future<String?>? _panelPreparation;
  int? _viewId;
  int _viewGeneration = 0;
  ARSessionManager? _session;
  ARObjectManager? _objects;
  ARAnchorManager? _anchors;
  ARNode? _node;
  Stopwatch? _cameraTime;
  int? _surfaceMs;
  int? _trackingMs;
  int? _arRequestToViewMs;
  DateTime? _sessionStartedAt;
  final _placementTimes = <int>[];
  static Future<void> _metricsWrites = Future.value();

  void _finishMetrics(String reason) {
    final started = _sessionStartedAt;
    final timer = _cameraTime;
    if (started == null || timer == null) return;
    _sessionStartedAt = null;
    timer.stop();
    final entry = jsonEncode({
      'startedAt': started.toIso8601String(),
      'firstSurfaceMs': _surfaceMs,
      'arRequestToViewMs': _arRequestToViewMs,
      'viewToCameraTrackingMs': _trackingMs,
      'tapToVisibleMs': _placementTimes.toList(),
      'sessionMs': timer.elapsedMilliseconds,
      'endReason': reason,
    });
    _metricsWrites = _metricsWrites.then((_) async {
      try {
        final path = await _paths.invokeMethod<String>('filesDirectory');
        if (path == null) throw StateError('AR kayıt dizini yok.');
        await File('$path/ar_sessions.jsonl')
            .writeAsString('$entry\n', mode: FileMode.append, flush: true);
        _log(entry);
      } catch (error) {
        _log('AR süreleri kaydedilemedi: $error');
      }
    });
  }

  @override
  void dispose() {
    _finishMetrics('dispose');
    super.dispose();
  }

  bool _placing = false;
  bool _saving = false;
  bool _closing = false;
  bool _allowPop = false;
  bool _placed = false;
  double _scale = 1;
  double _yaw = 0;

  bool get _active => _state == _ArPageState.ar;
  bool get _busy => _placing || _saving || _state == _ArPageState.checking;

  Future<void> _startAr() async {
    if (_busy || _active || _closing) return;
    final startup = Stopwatch()..start();
    setState(() {
      _state = _ArPageState.checking;
      _message = 'Kamera ve ARCore kontrol ediliyor…';
    });
    try {
      if (!Platform.isAndroid) {
        _showUnavailable('Evimde Gör bu cihazda 2D olarak kullanılabilir.');
        return;
      }
      final availability = await _availability.invokeMethod<String>(
        'checkAvailability',
      );
      if (!mounted || _closing) return;
      if (availability == null || !availability.startsWith('SUPPORTED_')) {
        _showUnavailable('Bu cihaz ARCore uygulamasını desteklemiyor.');
        return;
      }
      var permission = await Permission.camera.status;
      if (!permission.isGranted) permission = await Permission.camera.request();
      if (!mounted || _closing) return;
      if (!permission.isGranted) {
        setState(() {
          _state = _ArPageState.permissionDenied;
          _message = 'AR için kamera erişimine izin verin.';
        });
        return;
      }

      _trackingMs = null;
      _arRequestToViewMs = startup.elapsedMilliseconds;
      _surfaceMs = null;
      _placementTimes.clear();
      _sessionStartedAt = DateTime.now().toUtc();
      _cameraTime = Stopwatch()..start();
      setState(() {
        _state = _ArPageState.ar;
        _message = availability == 'SUPPORTED_INSTALLED'
            ? _searching
            : 'Google Play Services for AR kurulumu gerekebilir.';
      });
      _panelPreparation ??= _preparePanelAfterView();
    } catch (error) {
      _log('AR açılamadı: $error');
      _showUnavailable(
        'Kamera açılamadı. ARCore durumunu kontrol edip tekrar deneyin.',
      );
    }
  }

  Future<String?> _preparePanelAfterView() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _closing) return null;
    try {
      return await _preparePanelFiles();
    } catch (error) {
      _log('AR paneli hazırlanamadı: $error');
      return null;
    }
  }

  Future<String> _preparePanelFiles() async {
    final temporaryPath = await _paths.invokeMethod<String>(
      'temporaryDirectory',
    );
    if (temporaryPath == null) throw StateError('Geçici dizin bulunamadı.');
    await validateCompositionPng(widget.compositionPng);
    final folder = Directory('$temporaryPath/dekora_ar_panel');
    await folder.create(recursive: true);
    final image = File('${folder.path}/composition.png');
    final model = File('${folder.path}/composition_panel.gltf');
    await image.writeAsBytes(widget.compositionPng, flush: true);
    await model.writeAsString(
      buildBaselinePanelGltf(widget.compositionAspectRatio, readableBack: true),
      flush: true,
    );
    return model.path;
  }

  void _showUnavailable(String message) {
    if (!mounted || _closing) return;
    _finishMetrics('unavailable');
    setState(() {
      _clearPlacement();
      _viewId = null;
      _session = null;
      _objects = null;
      _anchors = null;
      _state = _ArPageState.unsupported;
      _message = message;
    });
  }

  Future<void> _onAndroidViewCreated(int id) async {
    if (!mounted || !_active || _closing) return;
    final session = ARSessionManager(
      id,
      context,
      PlaneDetectionConfig.horizontal,
    );
    final objects = ARObjectManager(id);
    _viewId = id;
    _session = session;
    _objects = objects;
    _anchors = ARAnchorManager(id);
    session.onPlaneOrPointTap = (results) => _onPlaneTapped(id, results);
    session.onTrackingStateChanged = (state, _) {
      if (_isCurrent(id) && state == 'TRACKING') {
        _trackingMs ??= _cameraTime?.elapsedMilliseconds;
      }
    };
    session.onHorizontalSurfaceFound = () {
      if (_isCurrent(id)) _surfaceMs ??= _cameraTime?.elapsedMilliseconds;
    };
    try {
      await _setPlanes(session, true);
      if (_isCurrent(id)) {
        objects.onInitialize(androidScaleFactor: 1, iosScaleFactor: 1);
      }
    } catch (error) {
      _log('AR oturumu açılamadı: $error');
      if (_isCurrent(id)) {
        _showUnavailable('AR oturumu başlatılamadı. Tekrar deneyin.');
      }
    }
  }

  Future<void> _setPlanes(ARSessionManager session, bool visible) =>
      session.onInitialize(
        showAnimatedGuide: false,
        showFeaturePoints: false,
        showPlanes: visible,
        showWorldOrigin: false,
        handleTaps: true,
        handlePans: false,
        handleRotation: false,
      );

  bool _isCurrent(int id) => mounted && !_closing && _active && _viewId == id;

  Future<void> _onPlaneTapped(int id, List<ARHitTestResult> results) async {
    if (!_isCurrent(id) || _placed || _busy) return;
    final session = _session;
    final anchors = _anchors;
    final objects = _objects;
    if (session == null || anchors == null || objects == null) return;
    final hit = results
        .where((result) => result.type == ARHitTestResultType.plane)
        .firstOrNull;
    if (hit == null) {
      setState(() => _message = 'Algılanan mavi zemine dokunun.');
      return;
    }

    setState(() {
      _placing = true;
      _message = 'Dekor zemine yerleştiriliyor…';
    });
    final elapsed = Stopwatch()..start();
    ARNode? node;
    final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
    var anchorAdded = false;
    try {
      final path = await (_panelPreparation ??= _preparePanelAfterView());
      if (!_isCurrent(id)) return;
      if (path == null) {
        _panelPreparation = null;
        setState(() => _message = 'Dekor hazırlanamadı. Tekrar dokunun.');
        return;
      }
      anchorAdded = await anchors.addAnchor(anchor) ?? false;
      if (!_isCurrent(id)) return;
      if (!anchorAdded) throw StateError('ARCore anchor oluşturamadı.');
      final cameraPose = await session.getCameraPose();
      final anchorPose = await session.getPose(anchor);
      if (!_isCurrent(id)) return;
      final orient = panelRotationFacingCamera(
        anchorTransform: anchorPose ?? hit.worldTransform,
        cameraPose: cameraPose,
      );
      _yaw = orient.w;
      node = createBaselinePanelNode(path, rotation: orient);
      _applyNodeScale(node);
      final queued = await objects.addNode(node, planeAnchor: anchor) ?? false;
      if (!_isCurrent(id)) return;
      if (!queued) throw StateError('Dekor isteği kabul edilmedi.');
      _log('Geçerli yüzey → model kuyruğu: ${elapsed.elapsedMilliseconds} ms');

      // Native sonuç bu node'un izlenen anchor ile Filament sahnesinde
      // çizildiği kareye bağlıdır. Future tamamlanınca timeout iptal olur.
      final visible = await _placementChannel(id)
          .invokeMethod<bool>('awaitPlacement', {'name': node.name})
          .timeout(const Duration(seconds: 8));
      if (!_isCurrent(id)) return;
      if (visible != true) throw StateError('Filament yerleşimi doğrulamadı.');
      setState(() {
        _node = node;
        _placed = true;
        _placing = false;
      });
      _placementTimes.add(elapsed.elapsedMilliseconds);
      _log('Geçerli yüzey → görünür dekor: ${elapsed.elapsedMilliseconds} ms');
    } catch (error) {
      _log('Yerleştirme tamamlanamadı: $error');
      if (!_isCurrent(id)) return;
      if (node != null) objects.removeNode(node);
      if (anchorAdded) anchors.removeAnchor(anchor);
      // Görünmeyen ya da geciken yerleşimin eski modelini yeni denemeye taşıma.
      if (node != null) {
        _reopenAr('Dekor yerleştirilemedi. Zemini tarayıp tekrar dokunun.');
      } else {
        setState(() => _message = 'Zemin sabitlenemedi. Tekrar dokunun.');
      }
    } finally {
      if (_isCurrent(id) && _placing) setState(() => _placing = false);
    }
  }

  void _applyNodeScale(ARNode node) {
    node.transform = vector.Matrix4.compose(
      vector.Vector3.zero(),
      vector.Quaternion.axisAngle(vector.Vector3(0, 1, 0), _yaw),
      vector.Vector3.all(_scale),
    );
  }

  void _changeScale(double amount) {
    setState(() {
      _scale = (_scale + amount).clamp(.6, 1.4);
      if (_node case final node?) _applyNodeScale(node);
    });
  }

  void _clearPlacement() {
    _node = null;
    _placed = false;
    _placing = false;
  }

  void _reopenAr(String message) {
    setState(() {
      _viewId = null;
      _session = null;
      _objects = null;
      _anchors = null;
      _clearPlacement();
      _viewGeneration++;
      _message = message;
    });
  }

  Future<void> _reset() async {
    if (_busy) return;
    final id = _viewId;
    if (!_active || id == null) {
      setState(() => _scale = 1);
      return;
    }
    final name = _node?.name;
    setState(() {
      _clearPlacement();
      _placing = true;
      _scale = 1;
      _message = _searching;
    });
    try {
      await _placementChannel(id)
          .invokeMethod<void>('resetPlacement', {'name': name})
          .timeout(const Duration(seconds: 2));
    } catch (error) {
      _log('AR sıfırlama: $error');
      if (_isCurrent(id)) _reopenAr(_searching);
    } finally {
      if (_isCurrent(id)) setState(() => _placing = false);
    }
  }

  Future<void> _saveCameraView() async {
    final id = _viewId;
    final node = _node;
    if (id == null || node == null || !_placed || _busy) return;
    setState(() => _saving = true);
    try {
      final png = await _placementChannel(id)
          .invokeMethod<Uint8List>('capturePlacement', {'name': node.name})
          .timeout(const Duration(seconds: 6));
      if (png == null || !_isCurrent(id)) return;
      await const MethodChannel('dekora/transfers')
          .invokeMethod<void>('saveImage', {'png': png});
      if (mounted) _notice('Görünüm Galeri’de DEKORA klasörüne kaydedildi.');
    } catch (error) {
      _log('AR görünümü kaydedilemedi: $error');
      if (mounted) {
        _notice('Görünüm kaydedilemedi. Dekoru kadraja alıp tekrar deneyin.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _log(String text) {
    assert(() {
      debugPrint('DEKORA_AR $text');
      return true;
    }());
  }

  void _show2D() {
    if (_busy || !_active || _closing) return;
    setState(() {
      _clearPlacement();
      _state = _ArPageState.ready;
      _viewId = null;
      _session = null;
      _objects = null;
      _anchors = null;
      _message = 'Kamerayı açıp dekoru zemine yerleştir.';
    });
    _finishMetrics('2d');
    // PlatformView kaldırıldığında eklentinin native dispose'u kamerayı kapatır.
  }

  Future<void> _close([bool checkMeasurements = false]) async {
    if (_closing) return;
    _closing = true;
    _finishMetrics('close');
    setState(() {
      _state = _ArPageState.ready;
      _allowPop = true;
      _viewId = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(checkMeasurements);
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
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
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(0.0, 560.0);
              final s = width / 909;
              return Center(
                child: SizedBox(
                  width: width,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14 * s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _brand(s),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            23 * s,
                            27 * s,
                            23 * s,
                            32 * s,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Evimde Gör.',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  color: _burgundy,
                                  fontSize: 64 * s,
                                  height: 1.08,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 13 * s),
                              Text(
                                'Seçtiğiniz dekoru evinizde AR ile önizleyin.',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 31 * s,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: _stage(s)),
                        SizedBox(height: 36 * s),
                        Row(
                          children: [
                            Expanded(
                              child: _action(
                                s,
                                Icons.download_outlined,
                                'Görünümü Kaydet',
                                _placed && !_busy ? _saveCameraView : null,
                                filled: true,
                              ),
                            ),
                            SizedBox(width: 20 * s),
                            Expanded(
                              child: _action(
                                s,
                                Icons.straighten,
                                'Ölçüleri Kontrol Et',
                                _busy ? null : () => _close(true),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            18 * s,
                            27 * s,
                            18 * s,
                            29 * s,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: _gold,
                                size: 34 * s,
                              ),
                              SizedBox(width: 11 * s),
                              Flexible(
                                child: Text(
                                  'AR görünümü temsili; ölçüleri ayrıca doğrulayın.',
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 25 * s,
                                    height: 1.1,
                                  ),
                                ),
                              ),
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
    ),
  );

  Widget _brand(double s) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: 129 * s),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DEKORA',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 56 * s,
                  letterSpacing: 3 * s,
                  color: _burgundy,
                  height: 1.05,
                ),
              ),
              Image.asset(
                'assets/editor/ar_header_leaf.png',
                height: 33 * s,
                excludeFromSemantics: true,
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              key: const Key('closeViewInRoom'),
              tooltip: 'Editöre dön',
              onPressed: _close,
              icon: Icon(Icons.arrow_back, color: _burgundy, size: 45 * s),
            ),
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.only(right: 20 * s),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, color: _burgundy, size: 47 * s),
                    SizedBox(width: 35 * s),
                    Icon(
                      Icons.shopping_cart_outlined,
                      color: _burgundy,
                      size: 47 * s,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _stage(double s) => ClipRRect(
    borderRadius: BorderRadius.circular(26 * s),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (_active)
          AndroidView(
            key: ValueKey(_viewGeneration),
            viewType: 'ar_flutter_plugin_plus',
            layoutDirection: TextDirection.ltr,
            creationParams: const <String, Object>{'dekoraPlacement': true},
            creationParamsCodec: const StandardMessageCodec(),
            onPlatformViewCreated: _onAndroidViewCreated,
          )
        else
          ColoredBox(
            color: const Color(0xffe9d9c8),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(38 * s),
                child: Transform.scale(
                  scale: _scale,
                  child: Image.memory(
                    widget.compositionPng,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: 26 * s,
          right: 24 * s,
          top: 27 * s,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(alignment: Alignment.topLeft, child: _status(s)),
              ),
              SizedBox(width: 14 * s),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _cream,
                  borderRadius: BorderRadius.circular(40 * s),
                ),
                child: Padding(
                  padding: EdgeInsets.all(7 * s),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mode(
                        s,
                        '2D',
                        !_active,
                        _active && !_busy ? _show2D : null,
                      ),
                      _mode(
                        s,
                        'AR',
                        _active,
                        !_active && !_busy ? _startAr : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_state == _ArPageState.permissionDenied)
          Align(
            alignment: Alignment.center,
            child: FilledButton(
              onPressed: openAppSettings,
              child: const Text('Uygulama ayarlarını aç'),
            ),
          ),
        Positioned(
          left: 26 * s,
          right: 24 * s,
          bottom: 27 * s,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FilledButton.icon(
                key: const Key('resetViewInRoom'),
                onPressed: _busy ? null : _reset,
                icon: Icon(Icons.replay_rounded, size: 42 * s),
                label: Text(
                  'Sıfırla',
                  style: TextStyle(
                    fontSize: 28 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  foregroundColor: _burgundy,
                  backgroundColor: _cream,
                  minimumSize: Size(0, 71 * s),
                  padding: EdgeInsets.symmetric(horizontal: 24 * s),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _cream,
                  borderRadius: BorderRadius.circular(40 * s),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Görsel ölçeği küçült',
                      onPressed: _busy || _scale <= .61
                          ? null
                          : () => _changeScale(-.1),
                      icon: Icon(Icons.remove, color: _burgundy, size: 41 * s),
                    ),
                    SizedBox(
                      height: 35 * s,
                      child: const VerticalDivider(
                        width: 1,
                        color: Color(0xffcbbdaf),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Görsel ölçeği büyüt',
                      onPressed: _busy || _scale >= 1.39
                          ? null
                          : () => _changeScale(.1),
                      icon: Icon(Icons.add, color: _burgundy, size: 41 * s),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _status(double s) {
    final color = _placed ? const Color(0xff285936) : _burgundy;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _placed ? const Color(0xffe6f0e4) : _cream,
        borderRadius: BorderRadius.circular(31 * s),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20 * s, vertical: 13 * s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _placed ? Icons.check_circle : Icons.info_outline,
              size: 36 * s,
              color: _placed ? const Color(0xff47874b) : _gold,
            ),
            SizedBox(width: 12 * s),
            Flexible(
              child: Text(
                _placed ? 'Dekor yerleştirildi' : _message,
                style: TextStyle(
                  color: color,
                  fontSize: (_placed ? 29 : 24) * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mode(double s, String text, bool active, VoidCallback? press) =>
      Semantics(
        selected: active,
        child: TextButton(
          key: text == 'AR' ? const Key('startViewInRoom') : null,
          onPressed: press,
          style: TextButton.styleFrom(
            minimumSize: Size(94 * s, 56 * s),
            padding: EdgeInsets.zero,
            foregroundColor: _ink,
            backgroundColor: active ? _burgundy : Colors.transparent,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: active ? Colors.white : _ink,
              fontSize: 27 * s,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );

  Widget _action(
    double s,
    IconData icon,
    String label,
    VoidCallback? onPressed, {
    bool filled = false,
  }) {
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 89 * s)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12 * s)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(23 * s)),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? _ink.withValues(alpha: .55)
            : filled
            ? Colors.white
            : _burgundy,
      ),
      backgroundColor: filled
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? const Color(0xffe9ded4)
                  : _burgundy,
            )
          : null,
      side: filled
          ? null
          : WidgetStatePropertyAll(
              BorderSide(color: _burgundy, width: 2.5 * s),
            ),
    );
    final contents = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 43 * s),
          SizedBox(width: 14 * s),
          Text(
            label,
            style: TextStyle(fontSize: 30 * s, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    return filled
        ? FilledButton(onPressed: onPressed, style: style, child: contents)
        : OutlinedButton(onPressed: onPressed, style: style, child: contents);
  }
}

@visibleForTesting
vector.Vector4 panelRotationFacingCamera({
  required vector.Matrix4 anchorTransform,
  required vector.Matrix4? cameraPose,
}) {
  if (cameraPose == null) return vector.Vector4(0, 1, 0, 0);
  final worldToAnchor = vector.Matrix4.copy(anchorTransform);
  final determinant = worldToAnchor.invert();
  if (determinant == 0) return vector.Vector4(0, 1, 0, 0);
  final cameraInAnchor = worldToAnchor.transform3(cameraPose.getTranslation());
  final yaw = math.atan2(cameraInAnchor.x, cameraInAnchor.z);
  return vector.Vector4(0, 1, 0, yaw);
}

@visibleForTesting
Future<({int width, int height, int nonTransparentPixels})>
validateCompositionPng(Uint8List bytes) async {
  if (bytes.isEmpty) {
    throw const FormatException('Kompozisyon PNG verisi boş.');
  }
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (rgba == null) {
        throw const FormatException('Kompozisyon pikselleri okunamadı.');
      }
      var visiblePixels = 0;
      for (var offset = 3; offset < rgba.lengthInBytes; offset += 4) {
        if (rgba.getUint8(offset) != 0) visiblePixels++;
      }
      if (visiblePixels == 0) {
        throw const FormatException('Kompozisyon PNG tamamen şeffaf.');
      }
      return (
        width: image.width,
        height: image.height,
        nonTransparentPixels: visiblePixels,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
