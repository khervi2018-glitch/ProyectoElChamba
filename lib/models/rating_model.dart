import 'package:cloud_firestore/cloud_firestore.dart';

// lib/models/rating_model.dart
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

  Map<String, dynamic> toMap() {
    return {
      'workerId': workerId,
      'clientId': clientId,
      'score': score,
      'comment': comment,
      'createdAt': createdAt,
    };
  }

  factory RatingModel.fromMap(String id, Map<String, dynamic> map) {

    return RatingModel(
      id: id,
      workerId: map['workerId'] as String,
      clientId: map['clientId'] as String,
      score: (map['score'] as num).toInt(),
      comment: map['comment'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
