// lib/features/contracts/model/contract.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Contract {
  final String id;
  final String clientId;
  final String workerId;
  final String status; // pending, active, completed, cancelled
  final DateTime createdAt;
  final String? description;

  Contract({
    required this.id,
    required this.clientId,
    required this.workerId,
    required this.status,
    required this.createdAt,
    this.description,
  });

  Map<String, dynamic> toMap() => {
    'clientId': clientId,
    'workerId': workerId,
    'status': status,
    'createdAt': createdAt,
    'description': description,
  };

  factory Contract.fromMap(String id, Map<String, dynamic> m) => Contract(
    id: id,
    clientId: m['clientId'],
    workerId: m['workerId'],
    status: m['status'],
    createdAt: (m['createdAt'] as Timestamp).toDate(),
    description: m['description'],
  );
}
