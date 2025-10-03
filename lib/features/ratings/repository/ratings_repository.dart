// lib/features/ratings/repository/ratings_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class RatingsRepository {
  final _db = FirebaseFirestore.instance;

  Future<void> rateWorker({
    required String workerId,
    required String clientId,
    required int stars, // 1..5
    String? comment,
  }) async {
    final ref = _db.collection('users').doc(workerId).collection('ratings').doc(clientId);
    await ref.set({
      'stars': stars,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // recalcular promedio
    final ratingsSnap = await _db.collection('users').doc(workerId).collection('ratings').get();
    if (ratingsSnap.docs.isEmpty) return;
    final avg = ratingsSnap.docs
      .map((d) => (d['stars'] as num).toDouble())
      .reduce((a,b) => a + b) / ratingsSnap.docs.length;

    await _db.collection('users').doc(workerId).update({'averageRating': avg});
  }
}
