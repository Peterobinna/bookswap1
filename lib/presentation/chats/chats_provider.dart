import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/chat_service.dart';
import '../../data/models/chat_thread.dart';
import '../../data/models/chat_message.dart';

class ChatsProvider extends ChangeNotifier {
  final ChatService service;
  ChatsProvider(this.service);

  String get currentUserId => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<ChatThread>> threads() => service.threadsFor(currentUserId);
  Stream<List<ChatMessage>> messages(String threadId) => service.messages(threadId);

  Future<String> ensureThreadWith(String otherUserId) => service.ensureThreadWith(otherUserId);

  Future<void> send(String threadId, String text) => service.sendMessage(threadId: threadId, text: text);
}