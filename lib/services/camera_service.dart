import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraCaptureResult {
  final String? localPath;
  final String estadoEvidencia;
  final String mensaje;

  CameraCaptureResult({
    this.localPath,
    required this.estadoEvidencia,
    required this.mensaje,
  });
}

class CameraService {
  CameraController? _controller;
  bool _isInitialized = false;

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;

  Future<bool> initializeCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        _isInitialized = false;
        return false;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _isInitialized = false;
        return false;
      }

      final selectedCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      await _controller?.dispose();
      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      _isInitialized = true;
      return true;
    } catch (_) {
      _isInitialized = false;
      return false;
    }
  }

  Future<CameraCaptureResult> captureEvidence() async {
    final permissionStatus = await Permission.camera.status;
    if (!permissionStatus.isGranted) {
      return CameraCaptureResult(
        estadoEvidencia: 'permiso_denegado',
        mensaje: 'Permiso de cámara denegado. La sesión se guardará sin foto.',
      );
    }

    if (!_isInitialized ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return CameraCaptureResult(
        estadoEvidencia: 'error_camara',
        mensaje:
            'Cámara no disponible. La sesión se guardará con respaldo seguro.',
      );
    }

    try {
      final file = await _controller!.takePicture();
      return CameraCaptureResult(
        localPath: file.path,
        estadoEvidencia: 'almacenada_local',
        mensaje: 'Foto capturada y resguardada localmente (Plan Spark).',
      );
    } catch (_) {
      return CameraCaptureResult(
        estadoEvidencia: 'error_camara',
        mensaje: 'Error al tomar la foto. La sesión igual se podrá guardar.',
      );
    }
  }

  Future<void> dispose() async {
    _isInitialized = false;
    await _controller?.dispose();
    _controller = null;
  }
}