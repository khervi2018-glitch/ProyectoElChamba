// lib/features/users/repository/users_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/model/app_user.dart';

class UsersRepository {
  final _db = FirebaseFirestore.instance;

  Future<List<AppUser>> getWorkers({String? category, String? query}) async {
    Query q = _db.collection('users').where('role', isEqualTo: 'trabajador');
    if (category != null && category.isNotEmpty) {
      q = q.where('category', isEqualTo: category);
    }
    final snap = await q.get();
    //var list = snap.docs.map((d) => AppUser.fromMap(d.data())).toList();
    var list = snap.docs
      .map((d) => AppUser.fromMap(d.data() as Map<String, dynamic>))
      .toList();


    if (query != null && query.isNotEmpty) {
      final qLower = query.toLowerCase();
      list = list.where((u) =>
        u.name.toLowerCase().contains(qLower) ||
        (u.category ?? '').toLowerCase().contains(qLower)
      ).toList();
    }
    return list;
  }

  Future<AppUser?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!);
  }
}
