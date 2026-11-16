import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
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
  static const _availabilityChannel = MethodChannel(
    'dekora/arcore_availability',
  );
  static const _pathsChannel = MethodChannel('dekora/app_paths');

  _ArPageState _state = _ArPageState.ready;
  String _message =
      'Kompozisyonu zemine dokunarak dik bir pano gibi yerleştir.';
  String? _panelGltfPath;
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;
  ARPlaneAnchor? _anchor;
  ARNode? _node;
  bool _closing = false;
  bool _allowPop = false;
  bool _surfaceReady = false;
  DateTime? _cameraStartRequestedAt;
  DateTime? _firstTrackingAt;
  DateTime? _firstPlaneHitAt;
  Duration? _planeToGuideDuration;
  Timer? _searchHintTimer;
  bool _placementInProgress = false;
  bool _compositionAdded = false;

  Future<void> _startAr() async {
    _cameraStartRequestedAt = DateTime.now();
    setState(() {
      _state = _ArPageState.checking;
      _message = 'ARCore desteği ve kamera izni kontrol ediliyor…';
    });

    try {
      if (!Platform.isAndroid) {
        _showUnsupported('Evimde Gör ilk sürümü yalnızca Android içindir.');
        return;
      }
      final availability = await _availabilityChannel.invokeMethod<String>(
        'checkAvailability',
      );
      if (availability == null || !availability.startsWith('SUPPORTED_')) {
        _showUnsupported(
          'Bu cihaz ARCore tarafından desteklenmiyor ($availability).',
        );
        return;
      }

      var permission = await Permission.camera.status;
      if (!permission.isGranted) permission = await Permission.camera.request();
      if (!permission.isGranted) {
        if (!mounted) return;
        setState(() {
          _state = _ArPageState.permissionDenied;
          _message = permission.isPermanentlyDenied
              ? 'Kamera izni kalıcı olarak reddedildi. Ayarlardan izin ver.'
              : 'Evimde Gör için kamera izni gerekiyor.';
        });
        return;
      }

      _panelGltfPath = await _preparePanelFiles();
      if (!mounted) return;
      setState(() {
        _state = _ArPageState.ar;
        _message = availability == 'SUPPORTED_INSTALLED'
            ? 'Zemini bulmak için telefonu yavaşça sağa sola hareket ettirin.'
            : 'Google Play Services for AR kurulumu/güncellemesi gerekebilir.';
      });
      _scheduleSearchHint();
    } on PlatformException catch (error) {
      _showUnsupported('ARCore kontrolü başarısız: ${error.message}');
    } catch (error) {
      _showUnsupported('Evimde Gör başlatılamadı: $error');
    }
  }

  Future<String> _preparePanelFiles() async {
    final temporaryPath = await _pathsChannel.invokeMethod<String>(
      'temporaryDirectory',
    );
    if (temporaryPath == null) {
      throw StateError('Uygulama geçici dizini bulunamadı.');
    }
    final panelDirectory = Directory('$temporaryPath/dekora_ar_panel');
    await panelDirectory.create(recursive: true);
    final imageFile = File('${panelDirectory.path}/composition.png');
    final gltfFile = File('${panelDirectory.path}/composition_panel.gltf');
    final pngDetails = await validateCompositionPng(widget.compositionPng);
    _logAr(
      'PNG doğrulandı: ${widget.compositionPng.length} bayt, '
      '${pngDetails.width}x${pngDetails.height}, '
      '${pngDetails.nonTransparentPixels} görünür piksel.',
    );
    await imageFile.writeAsBytes(widget.compositionPng, flush: true);
    await gltfFile.writeAsString(
      buildBaselinePanelGltf(widget.compositionAspectRatio),
      flush: true,
    );
    // Read back from disk so file-access errors surface before opening AR.
    final storedPng = await imageFile.readAsBytes();
    if (storedPng.length != widget.compositionPng.length ||
        await gltfFile.length() == 0) {
      throw StateError('Pano dosyaları doğrulanamadı.');
    }
    _logAr('Dosyalar okunabilir: PNG=${imageFile.path}, glTF=${gltfFile.path}');
    return gltfFile.path;
  }

  void _showUnsupported(String message) {
    if (!mounted) return;
    setState(() {
      _state = _ArPageState.unsupported;
      _message = message;
    });
  }

  Future<void> _onArViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) async {
    _sessionManager = sessionManager;
    _objectManager = objectManager;
    _anchorManager = anchorManager;
    sessionManager.onPlaneOrPointTap = _onPlaneTapped;
    sessionManager.onTrackingStateChanged = _onTrackingStateChanged;

    try {
      await _configureSession(showPlanes: true, showGuide: true);
      objectManager.onInitialize(androidScaleFactor: 1, iosScaleFactor: 1);
    } on PlatformException catch (error) {
      _showUnsupported('AR oturumu açılamadı: ${error.message}');
    } catch (error) {
      _showUnsupported('AR oturumu hatası: $error');
    }
  }

  void _onTrackingStateChanged(String state, String reason) {
    if (state == 'TRACKING' && _firstTrackingAt == null) {
      _firstTrackingAt = DateTime.now();
      if (mounted) setState(() {});
    }
  }

  void _scheduleSearchHint() {
    _searchHintTimer?.cancel();
    _searchHintTimer = Timer(const Duration(seconds: 10), () {
      if (_anchor == null && !_surfaceReady) {
        _setMessage(
          'Mavi alan görünüyorsa algılanan zemine dokunun. Görünmüyorsa desenli ve iyi aydınlatılmış bir zemini yavaşça tarayın.',
        );
      }
    });
  }

  Future<void> _configureSession({
    required bool showPlanes,
    required bool showGuide,
  }) async {
    await _sessionManager?.onInitialize(
      showAnimatedGuide: showGuide,
      autoHideCoachingOverlay: !showGuide,
      showFeaturePoints: false,
      showPlanes: showPlanes,
      showWorldOrigin: false,
      handleTaps: true,
      handlePans: false,
      handleRotation: false,
    );
  }

  Future<void> _onPlaneTapped(List<ARHitTestResult> results) async {
    _logAr(
      'Dokunma alındı: ${results.length} hit, '
      'türler=${results.map((result) => result.type.name).join(',')}',
    );
    if (_anchor != null) {
      _logAr('Yerleştirme atlandı: mevcut anchor var.');
      _setMessage('Yeniden yerleştirmek için “Sıfırla”ya bas.');
      return;
    }
    if (_placementInProgress) {
      _logAr('Yerleştirme atlandı: önceki deneme devam ediyor.');
      return;
    }

    ARHitTestResult? planeHit;
    for (final result in results) {
      if (result.type == ARHitTestResultType.plane) {
        planeHit = result;
        break;
      }
    }
    if (planeHit == null) {
      _logAr('Geçerli yatay plane hit bulunamadı.');
      _setMessage('Algılanan zemine tekrar dokunun.');
      return;
    }

    if (!_surfaceReady) {
      _surfaceReady = true;
      _firstPlaneHitAt = DateTime.now();
      _searchHintTimer?.cancel();
      _setMessage('Yerleştirmek için zemine dokunun.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final planeHitAt = _firstPlaneHitAt;
        if (!mounted || planeHitAt == null) return;
        setState(() {
          _planeToGuideDuration = DateTime.now().difference(planeHitAt);
        });
      });
    }
    _logAr('Geçerli yatay plane hit bulundu: mesafe=${planeHit.distance} m.');

    final gltfPath = _panelGltfPath;
    if (gltfPath == null) {
      _logAr('Yerleştirme başarısız: glTF yolu yok.', level: 900);
      _setMessage('Kompozisyon dosyası bulunamadı.');
      return;
    }
    _placementInProgress = true;
    _setMessage('Kompozisyon zemine yerleştiriliyor…');
    ARPlaneAnchor? addedAnchor;
    ARNode? pendingNode;
    try {
      final anchor = ARPlaneAnchor(transformation: planeHit.worldTransform);
      _logAr('Anchor oluşturma isteği gönderiliyor: ${anchor.name}.');
      final anchorAdded = await _anchorManager?.addAnchor(anchor) ?? false;
      _logAr('Anchor sonucu: $anchorAdded (${anchor.name}).');
      if (!anchorAdded) {
        _setMessage('Sabitleme noktası oluşturulamadı. Tekrar dokunun.');
        return;
      }
      addedAnchor = anchor;

      // Same node transform as physically visible 4aae073: no extra rotation.
      final node = createBaselinePanelNode(gltfPath);
      pendingNode = node;
      _logAr('Kompozisyon node isteği: ${node.name}; baseline=4aae073');
      final nodeAdded =
          await _objectManager?.addNode(node, planeAnchor: anchor) ?? false;
      _logAr('Node kuyruğa kabul sonucu: $nodeAdded (${node.name}).');
      if (!nodeAdded) {
        throw StateError('Kompozisyon node isteği reddedildi.');
      }

      _anchor = anchor;
      _node = node;
      _compositionAdded = true;
      _logAr(
        'Kompozisyon yükleme kuyruğuna alındı; görünürlük henüz doğrulanmadı.',
      );
      _setMessage(
        'Kompozisyon yükleme isteği alındı. Görünüyorsa onaylayın; görünmüyorsa yeniden deneyin.',
      );
    } catch (error, stackTrace) {
      _logAr(
        'Yerleştirme istisnası: $error',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      if (pendingNode != null) _objectManager?.removeNode(pendingNode);
      _node = null;
      _anchor = null;
      _compositionAdded = false;
      if (addedAnchor != null) {
        _anchorManager?.removeAnchor(addedAnchor);
      }
      _setMessage(
        'Yerleştirme tamamlanamadı. Algılanan zemine tekrar dokunun.',
      );
    } finally {
      _placementInProgress = false;
    }
  }

  Future<void> _resetPlacement() async {
    _logAr('Yerleştirme sıfırlanıyor.');
    final node = _node;
    final anchor = _anchor;
    if (node != null) _objectManager?.removeNode(node);
    if (anchor != null) _anchorManager?.removeAnchor(anchor);
    _node = null;
    _anchor = null;
    _compositionAdded = false;
    _surfaceReady = false;
    _firstPlaneHitAt = null;
    _planeToGuideDuration = null;
    await _configureSession(showPlanes: true, showGuide: true);
    _setMessage(
      'Zemini bulmak için telefonu yavaşça sağa sola hareket ettirin.',
    );
    _scheduleSearchHint();
  }

  Future<void> _confirmCompositionVisible() async {
    if (!_compositionAdded || _node == null || _anchor == null) return;
    await _configureSession(showPlanes: false, showGuide: false);
    _compositionAdded = false;
    _logAr(
      'Kompozisyon görünürlüğü kullanıcı tarafından onaylandı; rehber gizlendi.',
    );
    _setMessage(
      'Kompozisyon sabitlendi. Pano ölçeği görseldir; gerçek ürün ölçüsü değildir.',
    );
  }

  Future<void> _retryAfterInvisibleModel() async {
    _logAr('Görünmeyen model bildirildi; yerleştirme temizleniyor.');
    await _resetPlacement();
    _setMessage('Algılanan zemine tekrar dokunun.');
  }

  void _logAr(
    String message, {
    int level = 800,
    Object? error,
    StackTrace? stackTrace,
  }) {
    // Native Android log survives release builds (dart:developer may not).
    unawaited(
      _pathsChannel
          .invokeMethod<void>('logAr', {
            'message': '$message${error == null ? '' : ' | $error'}',
          })
          .catchError((Object failure) {
            debugPrint('DEKORA_AR log error: $failure; $message');
          }),
    );
  }

  void _setMessage(String message) {
    if (mounted) setState(() => _message = message);
  }

  Duration? _durationBetween(DateTime? start, DateTime? end) {
    if (start == null || end == null) return null;
    return end.difference(start);
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _searchHintTimer?.cancel();
    await _sessionManager?.dispose();
    _sessionManager = null;
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _searchHintTimer?.cancel();
    if (!_closing) _sessionManager?.dispose();
    _sessionManager = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF181818),
        appBar: AppBar(
          backgroundColor: const Color(0xFF741F35),
          foregroundColor: Colors.white,
          title: const Text('Evimde Gör'),
          leading: IconButton(
            key: const Key('closeViewInRoom'),
            onPressed: _close,
            tooltip: 'Editöre dön',
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: switch (_state) {
          _ArPageState.ar => _buildArView(),
          _ => _buildStartView(),
        },
      ),
    );
  }

  Widget _buildArView() {
    return Stack(
      fit: StackFit.expand,
      children: [
        ARView(
          onARViewCreated: _onArViewCreated,
          planeDetectionConfig: PlaneDetectionConfig.horizontal,
          permissionPromptDescription:
              'Evimde Gör için kamera erişimi gerekiyor.',
          permissionPromptButtonText: 'İzin ver',
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ArMessageCard(message: _message),
              const SizedBox(height: 8),
              _ArTimingCard(
                requestToTracking: _durationBetween(
                  _cameraStartRequestedAt,
                  _firstTrackingAt,
                ),
                planeToGuide: _planeToGuideDuration,
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 22,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_compositionAdded) ...[
                FilledButton.icon(
                  key: const Key('confirmCompositionVisibleButton'),
                  onPressed: _confirmCompositionVisible,
                  icon: const Icon(Icons.visibility),
                  label: const Text('Kompozisyon görünüyor'),
                ),
                TextButton(
                  key: const Key('compositionInvisibleButton'),
                  onPressed: _retryAfterInvisibleModel,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Görünmüyor, yeniden dene'),
                ),
              ],
              FilledButton.icon(
                key: const Key('resetViewInRoom'),
                onPressed: _placementInProgress ? null : _resetPlacement,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Yerleştirmeyi sıfırla'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStartView() {
    final checking = _state == _ArPageState.checking;
    final permissionDenied = _state == _ArPageState.permissionDenied;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.view_in_ar, color: Color(0xFFB68A3A), size: 72),
              const SizedBox(height: 18),
              const Text(
                'Kompozisyonunu mekâna yerleştir',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _ArMessageCard(message: _message),
              const SizedBox(height: 12),
              const Text(
                'Pano ölçeği yalnızca görsel önizlemedir; gerçek ürün ölçüsü değildir.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              if (checking)
                const CircularProgressIndicator()
              else ...[
                FilledButton.icon(
                  key: const Key('startViewInRoom'),
                  onPressed: _startAr,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamerayı aç'),
                ),
                if (permissionDenied)
                  TextButton(
                    onPressed: openAppSettings,
                    child: const Text('Uygulama ayarlarını aç'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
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
  final yaw = cameraInAnchor.z < 0 ? math.pi : 0.0;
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

class _ArMessageCard extends StatelessWidget {
  const _ArMessageCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB68A3A)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class _ArTimingCard extends StatelessWidget {
  const _ArTimingCard({
    required this.requestToTracking,
    required this.planeToGuide,
  });

  final Duration? requestToTracking;
  final Duration? planeToGuide;

  String _milliseconds(Duration? duration) =>
      duration == null ? 'bekleniyor' : '${duration.inMilliseconds} ms';

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white70, fontSize: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kamera isteği → AR takibi: ${_milliseconds(requestToTracking)}',
              ),
              const Text(
                'İlk canlı görüntü ve düzlemin ilk bulunduğu an: eklenti bildirmiyor',
              ),
              Text(
                'İlk geçerli düzlem dokunuşu → rehber: ${_milliseconds(planeToGuide)}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
