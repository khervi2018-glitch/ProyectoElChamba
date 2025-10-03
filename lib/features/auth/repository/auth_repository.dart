import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/app_user.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Registrar nuevo usuario
  Future<AppUser?> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String role,
    String? category,
  }) async {
    try {
      // Crear usuario en FirebaseAuth
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // Crear objeto AppUser
      final user = AppUser(
        uid: uid,
        name: name,
        phone: phone,
        email: email,
        role: role,
        category: category,
      );

      // Guardar en Firestore
      await _db.collection("users").doc(uid).set(user.toMap());

      return user;
    } catch (e) {
      print("❌ Error en signUp: $e");
      rethrow;
    }
  }

  /// Iniciar sesión
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return currentUserProfile();
    } catch (e) {
      print("❌ Error en signIn: $e");
      rethrow;
    }
  }

  /// Obtener perfil del usuario actual
  Future<AppUser?> currentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection("users").doc(user.uid).get();
    if (!doc.exists) return null;

    return AppUser.fromMap(doc.data() as Map<String, dynamic>);
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
