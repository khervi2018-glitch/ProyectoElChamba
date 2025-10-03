// lib/features/contracts/viewmodel/contracts_viewmodels.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/contract.dart';
import '../repository/contracts_repository.dart';

class ClientContractsViewModel extends ChangeNotifier {
  final _repo = ContractsRepository();
  List<Contract> _items = []; List<Contract> get items => _items;

  void listenMyContracts() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _repo.watchByClient(uid).listen((list) { _items = list; notifyListeners(); });
  }

  Future<String?> create(String workerId, {String? description}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _repo.createContract(clientId: uid, workerId: workerId, description: description);
  }
}

class WorkerContractsViewModel extends ChangeNotifier {
  final _repo = ContractsRepository();
  List<Contract> _items = []; List<Contract> get items => _items;

  void listenMyContracts() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _repo.watchByWorker(uid).listen((list) { _items = list; notifyListeners(); });
  }

  Future<void> setStatus(String id, String status) => _repo.updateStatus(id, status);
}
