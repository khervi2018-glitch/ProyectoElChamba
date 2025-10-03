import 'package:flutter/material.dart';
import '../model/app_user.dart';
import '../repository/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final _repo = AuthRepository();
  AppUser? _me;
  AppUser? get me => _me;

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

  Future<void> loadCurrentUser() async {
    _loading = true;
    notifyListeners();
    try {
      _me = await _repo.currentUserProfile();
      _error = null;
    } catch (e) {
      _error = 'No se pudo cargar el perfil';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<AppUser?> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String role,
    String? category,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      _me = await _repo.signUp(
        name: name,
        phone: phone,
        email: email,
        password: password,
        role: role,
        category: category,
      );
      _error = null;
      return _me;
    } catch (e) {
      _error = 'Error en registro: ${e.toString()}';
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<AppUser?> login(String email, String pass) async {
    _loading = true;
    notifyListeners();
    try {
      _me = await _repo.signIn(email: email, password: pass);
      _error = null;
      return _me;
    } catch (e) {
      _error = 'Credenciales inválidas';
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repo.signOut();
    _me = null;
    notifyListeners();
  }
}
