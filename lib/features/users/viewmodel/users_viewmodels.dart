// lib/features/users/viewmodel/users_viewmodel.dart
import 'package:flutter/material.dart';
import '../../auth/model/app_user.dart';
import '../repository/users_repository.dart';

class UsersViewModel extends ChangeNotifier {
  final _repo = UsersRepository();

  List<AppUser> _workers = [];
  List<AppUser> get workers => _workers;

  bool _loading = false; bool get loading => _loading;
  String? _error; String? get error => _error;

  Future<void> searchWorkers({String? category, String? query}) async {
    _loading = true; notifyListeners();
    try { _workers = await _repo.getWorkers(category: category, query: query); _error = null; }
    catch (e) { _error = 'No se pudo cargar trabajadores'; }
    finally { _loading = false; notifyListeners(); }
  }
}
