import 'dart:io';

import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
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

enum _ExperimentState { ready, checking, permissionDenied, unsupported, ar }

class ArExperimentPage extends StatefulWidget {
  const ArExperimentPage({super.key});

  @override
  State<ArExperimentPage> createState() => _ArExperimentPageState();
}

class _ArExperimentPageState extends State<ArExperimentPage> {
  static const _availabilityChannel = MethodChannel(
    'dekora/arcore_availability',
  );

  _ExperimentState _state = _ExperimentState.ready;
  String _message = 'Bu ayrı deney, yatay yüzey ve anchor davranışını sınar.';
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;
  ARPlaneAnchor? _anchor;
  ARNode? _node;
  bool _closing = false;

  Future<void> _startExperiment() async {
    setState(() {
      _state = _ExperimentState.checking;
      _message = 'ARCore desteği ve servis durumu kontrol ediliyor…';
    });

    try {
      if (!Platform.isAndroid) {
        _showUnsupported('Bu teknik deney yalnızca Android içindir.');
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
          _state = _ExperimentState.permissionDenied;
          _message = permission.isPermanentlyDenied
              ? 'Kamera izni kalıcı olarak reddedildi. Ayarlardan izin ver.'
              : 'AR denemesi için kamera izni gerekiyor.';
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _state = _ExperimentState.ar;
        _message = availability == 'SUPPORTED_INSTALLED'
            ? 'Telefonu yavaşça hareket ettir; noktalı yatay yüzeyi bul.'
            : 'Google Play Services for AR kurulumu/güncellemesi gerekebilir.';
      });
    } on PlatformException catch (error) {
      _showUnsupported('ARCore kontrolü başarısız: ${error.message}');
    } catch (error) {
      _showUnsupported('AR denemesi başlatılamadı: $error');
    }
  }

  void _showUnsupported(String message) {
    if (!mounted) return;
    setState(() {
      _state = _ExperimentState.unsupported;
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
    sessionManager.onTrackingStateChanged = (trackingState, reason) {
      if (!mounted || trackingState == 'TRACKING') return;
      setState(() {
        _message = 'Takip sınırlı: $reason. Telefonu yavaşça hareket ettir.';
      });
    };

    try {
      await sessionManager.onInitialize(
        showAnimatedGuide: true,
        showFeaturePoints: false,
        showPlanes: true,
        showWorldOrigin: false,
        handleTaps: true,
        handlePans: false,
        handleRotation: false,
      );
      objectManager.onInitialize(androidScaleFactor: 1, iosScaleFactor: 1);
    } on PlatformException catch (error) {
      _showUnsupported('AR oturumu açılamadı: ${error.message}');
    } catch (error) {
      _showUnsupported('AR oturumu hatası: $error');
    }
  }

  Future<void> _onPlaneTapped(List<ARHitTestResult> results) async {
    if (_anchor != null) {
      _setMessage(
        'Tek nesne sınırı: yeniden yerleştirmek için “Sıfırla”ya bas.',
      );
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
      _setMessage('Yatay yüzey bulunamadı; gösterilen düzleme dokun.');
      return;
    }

    final anchor = ARPlaneAnchor(transformation: planeHit.worldTransform);
    final anchorAdded = await _anchorManager?.addAnchor(anchor) ?? false;
    if (!anchorAdded) {
      _setMessage('Anchor eklenemedi. Yüzeyi yeniden tara ve tekrar dene.');
      return;
    }

    final node = ARNode(
      type: NodeType.localGLTF2,
      uri: 'assets/ar/test_cube.gltf',
      position: vector.Vector3.zero(),
      scale: vector.Vector3.all(1),
    );
    final nodeAdded =
        await _objectManager?.addNode(node, planeAnchor: anchor) ?? false;
    if (!nodeAdded) {
      _anchorManager?.removeAnchor(anchor);
      _setMessage('Test küpü anchor üzerine eklenemedi.');
      return;
    }

    _anchor = anchor;
    _node = node;
    _setMessage(
      '20 cm altın test küpü yerleştirildi. Telefonu yana ve ileri-geri hareket ettir.',
    );
  }

  Future<void> _resetPlacement() async {
    final node = _node;
    final anchor = _anchor;
    if (node != null) _objectManager?.removeNode(node);
    if (anchor != null) _anchorManager?.removeAnchor(anchor);
    _node = null;
    _anchor = null;
    _setMessage('Yerleştirme sıfırlandı. Yatay yüzeye yeniden dokun.');
  }

  void _setMessage(String message) {
    if (!mounted) return;
    setState(() => _message = message);
  }

  Future<void> _closeExperiment() async {
    if (_closing) return;
    _closing = true;
    await _sessionManager?.dispose();
    _sessionManager = null;
    await SystemNavigator.pop();
  }

  @override
  void dispose() {
    if (!_closing) _sessionManager?.dispose();
    _sessionManager = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && !_closing) _sessionManager?.dispose();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF181818),
        appBar: AppBar(
          backgroundColor: const Color(0xFF741F35),
          foregroundColor: Colors.white,
          title: const Text('AR teknik denemesi'),
          leading: IconButton(
            key: const Key('closeArExperiment'),
            onPressed: _closeExperiment,
            tooltip: 'Denemeden çık',
            icon: const Icon(Icons.close),
          ),
        ),
        body: switch (_state) {
          _ExperimentState.ar => _buildArView(),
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
              'Yüzey algılama için kamera erişimi gerekiyor.',
          permissionPromptButtonText: 'İzin ver',
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 12,
          child: _MessageCard(message: _message),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 22,
          child: FilledButton.icon(
            key: const Key('resetPlacement'),
            onPressed: _resetPlacement,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Yerleştirmeyi sıfırla'),
          ),
        ),
      ],
    );
  }

  Widget _buildStartView() {
    final checking = _state == _ExperimentState.checking;
    final permanentlyDenied = _state == _ExperimentState.permissionDenied;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.view_in_ar, color: Color(0xFFB68A3A), size: 72),
              const SizedBox(height: 20),
              const Text(
                'Yüzey + anchor denemesi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _MessageCard(message: _message),
              const SizedBox(height: 18),
              const Text(
                'Nesne: internetsiz, temsili altın küp\nBoyut: 20 × 20 × 20 cm',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              if (checking)
                const CircularProgressIndicator()
              else ...[
                FilledButton.icon(
                  key: const Key('startArExperiment'),
                  onPressed: _startExperiment,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('AR denemesini başlat'),
                ),
                if (permanentlyDenied)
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

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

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
