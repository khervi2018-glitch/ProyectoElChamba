// 📂 lib/features/auth/viewmodel/auth_viewmodel.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// 🔹 Modelo de datos del usuario autenticado
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? role;
  final String? category;
  final String? address;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.role,
    this.category,
    this.address,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      role: data['role'],
      category: data['category'],
      address: data['address'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'category': category,
      'address': address,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

/// 🔹 ViewModel principal de autenticación
class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? _me;
  bool _loading = false;
  String? _error;

  AppUser? get me => _me;
  bool get loading => _loading;
  String? get error => _error;

  /// ✅ Registrar nuevo usuario
  Future<User?> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? category,
    String? address,
  }) async {
    _setLoading(true);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user == null) throw Exception("No se pudo crear el usuario.");

      final appUser = AppUser(
        uid: user.uid,
        name: name,
        email: email,
        phone: phone,
        role: role,
        category: category,
        address: address,
      );

      await _db.collection('users').doc(user.uid).set(appUser.toMap());
      _me = appUser;
      _setLoading(false);
      notifyListeners();
      return user;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? "Error desconocido en registro");
      return null;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  /// ✅ Iniciar sesión
  Future<User?> login(String email, String password) async {
    _setLoading(true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await loadCurrentUser();
      _setLoading(false);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? "Error en inicio de sesión");
      return null;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  /// ✅ Cargar datos del usuario actual (Firestore)
  Future<void> loadCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return;

    _setLoading(true);
    try {
      final doc = await _db.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists && doc.data() != null) {
        _me = AppUser.fromMap(doc.id, doc.data()!);
      } else {
        _me = AppUser(
          uid: firebaseUser.uid,
          name: firebaseUser.email ?? 'Usuario sin nombre',
          email: firebaseUser.email ?? '',
        );
      }
    } catch (e) {
      _setError("Error al cargar usuario: $e");
    } finally {
      _setLoading(false);
    }
  }

  /// ✅ Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
    _me = null;
    notifyListeners();
  }

  // 🔧 Helpers internos
  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String msg) {
    _error = msg;
    _loading = false;
    notifyListeners();
  }
}
