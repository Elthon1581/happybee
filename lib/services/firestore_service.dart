import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brushing_session_model.dart';
import '../models/child_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<ChildModel?> getChildByGuardian(String apoderadoUid) async {
    final query = await _firestore
        .collection('children')
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return ChildModel.fromMap(doc.id, doc.data());
  }

  Future<ChildModel> saveChildProfile({
    String? childId,
    required String apoderadoUid,
    required String nombre,
    required int edad,
    required String avatar,
  }) async {
    final docRef = childId != null && childId.isNotEmpty
        ? _firestore.collection('children').doc(childId)
        : _firestore.collection('children').doc();

    final child = ChildModel(
      id: docRef.id,
      apoderadoUid: apoderadoUid,
      nombre: nombre.trim(),
      edad: edad,
      avatar: avatar,
      updatedAt: DateTime.now(),
    );

    await docRef.set(child.toMap(), SetOptions(merge: true));
    return child;
  }

  Future<void> saveBrushingSession(BrushingSessionModel session) async {
    final docRef = session.id.isNotEmpty
        ? _firestore.collection('brushing_sessions').doc(session.id)
        : _firestore.collection('brushing_sessions').doc();

    await docRef.set(session.toMap());
  }

  Future<List<BrushingSessionModel>> getSessionsByGuardian({
    required String apoderadoUid,
    String? childId,
  }) async {
    var query = _firestore
        .collection('brushing_sessions')
        .where('apoderadoUid', isEqualTo: apoderadoUid);

    if (childId != null && childId.isNotEmpty) {
      query = query.where('childId', isEqualTo: childId);
    }

    final snapshot = await query.get();
    final list = snapshot.docs
        .map((doc) => BrushingSessionModel.fromMap(doc.id, doc.data()))
        .toList();

    list.sort((a, b) => b.fecha.compareTo(a.fecha));
    return list;
  }
}