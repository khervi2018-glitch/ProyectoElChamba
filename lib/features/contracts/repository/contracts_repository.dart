// lib/features/contracts/repository/contracts_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/contract.dart';

class ContractsRepository {
  final _db = FirebaseFirestore.instance;

  Future<String> createContract({
    required String clientId,
    required String workerId,
    String? description,
  }) async {
    final ref = await _db.collection('contracts').add({
      'clientId': clientId,
      'workerId': workerId,
      'status': 'pending',
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<Contract>> watchByClient(String clientId) {
    return _db.collection('contracts')
      .where('clientId', isEqualTo: clientId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Contract.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Contract>> watchByWorker(String workerId) {
    return _db.collection('contracts')
      .where('workerId', isEqualTo: workerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Contract.fromMap(d.id, d.data())).toList());
  }

  Future<Contract?> getById(String id) async {
    final d = await _db.collection('contracts').doc(id).get();
    if (!d.exists) return null;
    return Contract.fromMap(d.id, d.data()!);
  }

  Future<void> updateStatus(String id, String status) {
    return _db.collection('contracts').doc(id).update({'status': status});
  }
}
