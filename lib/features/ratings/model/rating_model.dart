import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de calificación entre cliente ↔ trabajador
class RatingModel {
  final String id;
  final String workerId;
  final String clientId;
  final int score;
  final String? comment;
  final DateTime createdAt;

  RatingModel({
    required this.id,
    required this.workerId,
    required this.clientId,
    required this.score,
    this.comment,
    required this.createdAt,
  });

  /// ✅ Convierte el modelo a mapa para subir a Firestore
  Map<String, dynamic> toMap() {
    return {
      'workerId': workerId,
      'clientId': clientId,
      'score': score,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// ✅ Crea el modelo desde Firestore
  factory RatingModel.fromMap(String id, Map<String, dynamic> map) {
    return RatingModel(
      id: id,
      workerId: (map['workerId'] ?? '') as String,
      clientId: (map['clientId'] ?? '') as String,
      score: (map['score'] is num) ? (map['score'] as num).toInt() : 0,
      comment: map['comment'] as String?,
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
