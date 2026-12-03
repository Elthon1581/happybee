import 'package:cloud_firestore/cloud_firestore.dart';

class ChildModel {
  final String id;
  final String apoderadoUid;
  final String nombre;
  final int edad;
  final String avatar;
  final DateTime? updatedAt;

  ChildModel({
    required this.id,
    required this.apoderadoUid,
    required this.nombre,
    required this.edad,
    required this.avatar,
    this.updatedAt,
  });

  factory ChildModel.fromMap(String id, Map<String, dynamic> data) {
    final ts = data['updatedAt'];
    final rawEdad = data['edad'];
    return ChildModel(
      id: id,
      apoderadoUid: (data['apoderadoUid'] ?? '').toString(),
      nombre: (data['nombre'] ?? '').toString(),
      edad: rawEdad is int ? rawEdad : int.tryParse(rawEdad.toString()) ?? 8,
      avatar: (data['avatar'] ?? 'bee_explorer').toString(),
      updatedAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'apoderadoUid': apoderadoUid,
      'nombre': nombre,
      'edad': edad,
      'avatar': avatar,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}