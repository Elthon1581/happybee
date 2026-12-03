import 'package:flutter/material.dart';
import '../models/brushing_session_model.dart';
import '../models/child_model.dart';
import '../services/firestore_service.dart';

class HappyBeeProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  ChildModel? _activeChild;
  List<BrushingSessionModel> _sessions = [];
  bool _isLoading = false;
  bool _isSavingSession = false;
  String? _errorMessage;

  ChildModel? get activeChild => _activeChild;
  List<BrushingSessionModel> get sessions => _sessions;
  bool get isLoading => _isLoading;
  bool get isSavingSession => _isSavingSession;
  String? get errorMessage => _errorMessage;

  int get totalCompletedSessions =>
      _sessions.where((s) => s.estado == 'completada').length;

  int get sessionsThisWeek {
    final limit = DateTime.now().subtract(const Duration(days: 7));
    return _sessions.where((s) => s.fecha.isAfter(limit)).length;
  }

  Future<void> loadGuardianData(String apoderadoUid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activeChild = await _firestoreService.getChildByGuardian(apoderadoUid);
      if (_activeChild != null) {
        _sessions = await _firestoreService.getSessionsByGuardian(
          apoderadoUid: apoderadoUid,
          childId: _activeChild!.id,
        );
      } else {
        _sessions = [];
      }
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los datos desde Firestore.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveChild({
    required String apoderadoUid,
    required String nombre,
    required int edad,
    required String avatar,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activeChild = await _firestoreService.saveChildProfile(
        childId: _activeChild?.id,
        apoderadoUid: apoderadoUid,
        nombre: nombre,
        edad: edad,
        avatar: avatar,
      );
      _sessions = await _firestoreService.getSessionsByGuardian(
        apoderadoUid: apoderadoUid,
        childId: _activeChild!.id,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Error al guardar el perfil infantil.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> recordBrushingSession({
    required String sessionId,
    required String apoderadoUid,
    required int duracion,
    required String estadoEvidencia,
    String? evidenciaUrl,
  }) async {
    if (_isSavingSession || _activeChild == null) return false;

    _isSavingSession = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = BrushingSessionModel(
        id: sessionId,
        childId: _activeChild!.id,
        apoderadoUid: apoderadoUid,
        fecha: DateTime.now(),
        duracion: duracion,
        estado: 'completada',
        evidenciaUrl: evidenciaUrl,
        estadoEvidencia: estadoEvidencia,
      );

      await _firestoreService.saveBrushingSession(session);
      _sessions = await _firestoreService.getSessionsByGuardian(
        apoderadoUid: apoderadoUid,
        childId: _activeChild!.id,
      );
      _isSavingSession = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'No se pudo guardar la sesión de cepillado.';
      _isSavingSession = false;
      notifyListeners();
      return false;
    }
  }

  void clearData() {
    _activeChild = null;
    _sessions = [];
    _errorMessage = null;
    notifyListeners();
  }
}