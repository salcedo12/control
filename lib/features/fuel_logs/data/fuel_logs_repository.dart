import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FuelLogsRepository {
  FuelLogsRepository(this._db, this._storage);

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('fuel_logs');

  Future<String> createFuelLog({
    required String uid,
    required String createdByName,
    required String projectId,
    required String projectName,
    required String plate,
    required File photoFile,
    required Uint8List signaturePng,
  }) async {
    final doc = _col.doc();
    final logId = doc.id;

    final photoRef = _storage.ref('fuel_logs/$uid/$logId/photo.jpg');
    final sigRef = _storage.ref('fuel_logs/$uid/$logId/signature.png');

    await photoRef.putFile(
      photoFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final photoUrl = await photoRef.getDownloadURL();

    // Firma (bytes PNG)
    await sigRef.putData(
      signaturePng,
      SettableMetadata(contentType: 'image/png'),
    );
    final signatureUrl = await sigRef.getDownloadURL();

    await doc.set({
      'projectId': projectId,
      'projectName': projectName,
      'plate': plate.trim(),
      'createdByUid': uid,
      'createdByName': createdByName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'photoUrl': photoUrl,
      'signatureUrl': signatureUrl,
    });

    return logId;
  }

  /// Worker: escucha solo sus registros (ordenados por fecha desc).
  Stream<List<FuelLog>> watchMyFuelLogs(String uid) {
    return _col
        .where('createdByUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(FuelLog.fromDoc).toList());
  }

  /// Admin: escucha todos los registros (ordenados por fecha desc).
  Stream<List<FuelLog>> watchAllFuelLogs() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(FuelLog.fromDoc).toList());
  }

  /// Admin: consulta con filtros (opcional).
  /// Nota: Firestore puede pedir índices compuestos si combinas where+orderBy.
  Stream<List<FuelLog>> watchFuelLogsFiltered({
    String? projectId,
    String? plate,
    String? createdByUid,
  }) {
    Query<Map<String, dynamic>> q = _col;

    if (projectId != null && projectId.trim().isNotEmpty) {
      q = q.where('projectId', isEqualTo: projectId.trim());
    }
    if (plate != null && plate.trim().isNotEmpty) {
      q = q.where('plate', isEqualTo: plate.trim());
    }
    if (createdByUid != null && createdByUid.trim().isNotEmpty) {
      q = q.where('createdByUid', isEqualTo: createdByUid.trim());
    }

    q = q.orderBy('createdAt', descending: true);

    return q.snapshots().map((snap) => snap.docs.map(FuelLog.fromDoc).toList());
  }
}

class FuelLog {
  FuelLog({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.plate,
    required this.createdByUid,
    required this.createdByName,
    required this.createdAt,
    required this.photoUrl,
    required this.signatureUrl,
  });

  final String id;
  final String projectId;
  final String projectName;
  final String plate;
  final String createdByUid;
  final String createdByName;
  final DateTime? createdAt;
  final String photoUrl;
  final String signatureUrl;

  static FuelLog fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    final ts = data['createdAt'];
    DateTime? createdAt;
    if (ts is Timestamp) createdAt = ts.toDate();

    return FuelLog(
      id: doc.id,
      projectId: (data['projectId'] ?? '') as String,
      projectName: (data['projectName'] ?? '') as String,
      plate: (data['plate'] ?? '') as String,
      createdByUid: (data['createdByUid'] ?? '') as String,
      createdByName: (data['createdByName'] ?? '') as String,
      createdAt: createdAt,
      photoUrl: (data['photoUrl'] ?? '') as String,
      signatureUrl: (data['signatureUrl'] ?? '') as String,
    );
  }
}
