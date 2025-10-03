// lib/features/chat/model/message.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;

  Message({required this.id, required this.senderId, required this.text, required this.createdAt});

  Map<String, dynamic> toMap() => {
    'senderId': senderId,
    'text': text,
    'createdAt': createdAt,
  };

  factory Message.fromMap(String id, Map<String, dynamic> m) => Message(
    id: id,
    senderId: m['senderId'],
    text: m['text'],
    createdAt: (m['createdAt'] as Timestamp).toDate(),
  );
}
