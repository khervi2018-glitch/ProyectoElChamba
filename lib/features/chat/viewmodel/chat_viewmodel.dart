// lib/features/chat/viewmodel/chat_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../chat/model/message.dart';
import '../../chat/repository/chat_repository.dart';
import '../../../core/utils/chat_id.dart';

class ChatViewModel extends ChangeNotifier {
  final _repo = ChatRepository();
  List<Message> _messages = []; List<Message> get messages => _messages;

  String? _chatId; String? get chatId => _chatId;

  void listenChat(String peerId) {
    final me = FirebaseAuth.instance.currentUser?.uid;
    if (me == null) return;
    _chatId = buildChatId(me, peerId);
    _repo.watchMessages(_chatId!).listen((list) { _messages = list; notifyListeners(); });
  }

  Future<void> send(String text) async {
    final me = FirebaseAuth.instance.currentUser?.uid;
    if (me == null || _chatId == null || text.trim().isEmpty) return;
    await _repo.sendMessage(_chatId!, me, text.trim());
  }
}
