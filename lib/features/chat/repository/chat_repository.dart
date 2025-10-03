// lib/features/chat/repository/chat_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../chat/model/message.dart';

class ChatRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<Message>> watchMessages(String chatId) {
    return _db.collection('chats').doc(chatId).collection('messages')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Message.fromMap(d.id, d.data())).toList());
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    final ref = _db.collection('chats').doc(chatId).collection('messages').doc();
    await ref.set({
      'senderId': senderId,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // opcional: actualizar último mensaje en chats/{chatId}
    await _db.collection('chats').doc(chatId).set({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
