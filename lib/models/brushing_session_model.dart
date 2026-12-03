import 'package:cloud_firestore/cloud_firestore.dart';

class BrushingSessionModel {
  final String id;
  final String childId;
  final String apoderadoUid;
  final DateTime fecha;
  final int duracion;
  final String estado;
  final String? evidenciaUrl;
  final String estadoEvidencia;

  BrushingSessionModel({
    required this.id,
    required this.childId,
    required this.apoderadoUid,
    required this.fecha,
    required this.duracion,
    required this.estado,
    this.evidenciaUrl,
    required this.estadoEvidencia,
  });

  factory BrushingSessionModel.fromMap(String id, Map<String, dynamic> data) {
    final ts = data['fecha'];
    final rawDuracion = data['duracion'];
    return BrushingSessionModel(
      id: id,
      childId: (data['childId'] ?? '').toString(),
      apoderadoUid: (data['apoderadoUid'] ?? '').toString(),
      fecha: ts is Timestamp ? ts.toDate() : DateTime.now(),
      duracion: rawDuracion is int
          ? rawDuracion
          : int.tryParse(rawDuracion.toString()) ?? 0,
      estado: (data['estado'] ?? 'completada').toString(),
      evidenciaUrl: data['evidenciaUrl']?.toString(),
      estadoEvidencia: (data['estadoEvidencia'] ?? 'sin_evidencia').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'apoderadoUid': apoderadoUid,
      'fecha': Timestamp.fromDate(fecha),
      'duracion': duracion,
      'estado': estado,
      'evidenciaUrl': evidenciaUrl,
      'estadoEvidencia': estadoEvidencia,
    };
  }
}