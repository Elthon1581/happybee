import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/happybee_provider.dart';
import '../../services/camera_service.dart';
import '../../theme/app_theme.dart';

class BrushingSessionScreen extends StatefulWidget {
  const BrushingSessionScreen({super.key});

  @override
  State<BrushingSessionScreen> createState() => _BrushingSessionScreenState();
}

class _BrushingSessionScreenState extends State<BrushingSessionScreen> {
  final CameraService _cameraService = CameraService();
  final String _sessionId = DateTime.now().millisecondsSinceEpoch.toString();

  Timer? _timer;
  int _targetSeconds = 120;
  int _remainingSeconds = 120;
  bool _isRunning = false;
  bool _isCompleted = false;
  bool _cameraReady = false;
  bool _isCapturing = false;

  String? _capturedPath;
  String _estadoEvidencia = 'sin_evidencia';
  String _evidenceNotice = 'Captura una foto durante o al terminar la sesión.';

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final ready = await _cameraService.initializeCamera();
    if (!mounted) return;
    setState(() {
      _cameraReady = ready;
      if (!ready) {
        _estadoEvidencia = 'permiso_denegado';
        _evidenceNotice =
            'Sin acceso a cámara o permiso no concedido. Puedes guardar la sesión igual.';
      }
    });
  }

  void _startOrPauseTimer() {
    if (_isCompleted) return;

    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isCompleted = true;
        });
      }
    });
  }

  void _setDemoDuration(int seconds) {
    if (_isRunning) return;
    setState(() {
      _targetSeconds = seconds;
      _remainingSeconds = seconds;
      _isCompleted = false;
    });
  }

  Future<void> _takePhoto() async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);

    final result = await _cameraService.captureEvidence();
    if (!mounted) return;

    setState(() {
      _isCapturing = false;
      _capturedPath = result.localPath;
      _estadoEvidencia = result.estadoEvidencia;
      _evidenceNotice = result.mensaje;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.mensaje)),
    );
  }

  Future<void> _saveSession() async {
    final uid = context.read<AuthProvider>().firebaseUser?.uid;
    final happyBee = context.read<HappyBeeProvider>();
    if (uid == null || happyBee.isSavingSession) return;

    final elapsed = _targetSeconds - _remainingSeconds;
    final ok = await happyBee.recordBrushingSession(
      sessionId: _sessionId,
      apoderadoUid: uid,
      duracion: elapsed > 0 ? elapsed : _targetSeconds,
      estadoEvidencia: _estadoEvidencia,
      evidenciaUrl: null,
    );

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesión guardada en Firestore')),
      );
      Navigator.pop(context);
    }
  }

  String _stageMessage() {
    if (_isCompleted) return '¡Excelente trabajo! Cepillado completado.';
    if (_remainingSeconds > 90) return 'Cuadrante superior derecho: movimientos suaves.';
    if (_remainingSeconds > 60) return 'Cuadrante superior izquierdo: ¡sigue así!';
    if (_remainingSeconds > 30) return 'Cuadrante inferior izquierdo: limpia muelas y bordes.';
    return 'Cuadrante inferior derecho y lengua: ¡últimos segundos!';
  }

  String _formatClock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final happyBee = context.watch<HappyBeeProvider>();
    final camController = _cameraService.controller;
    final progress = _targetSeconds == 0
        ? 0.0
        : (_targetSeconds - _remainingSeconds) / _targetSeconds;

    return Scaffold(
      appBar: AppBar(title: const Text('Sesión de Cepillado')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('2 min (120s)'),
                    selected: _targetSeconds == 120,
                    onSelected: (_) => _setDemoDuration(120),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Prueba rápida (10s)'),
                    selected: _targetSeconds == 10,
                    onSelected: (_) => _setDemoDuration(10),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        _formatClock(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.skySecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        color: AppTheme.mintAccent,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _stageMessage(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.charcoalText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _isCompleted ? null : _startOrPauseTimer,
                        icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(
                          _isCompleted
                              ? 'Completado'
                              : (_isRunning ? 'Pausar' : 'Iniciar temporizador'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Evidencia fotográfica (Cámara)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _evidenceNotice,
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      if (_cameraReady &&
                          camController != null &&
                          camController.value.isInitialized)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 190,
                            child: CameraPreview(camController),
                          ),
                        ),
                      if (_capturedPath != null) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_capturedPath!),
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isCapturing ? null : _takePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(
                          _isCapturing ? 'Capturando...' : 'Capturar foto',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: happyBee.isSavingSession ? null : _saveSession,
                icon: const Icon(Icons.save),
                label: Text(
                  happyBee.isSavingSession
                      ? 'Guardando sesión...'
                      : 'Finalizar y guardar sesión',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}