import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/chat_message.dart';
import '../data/models/chat_thread.dart';

class ChatService {
  final FirebaseFirestore _db;
  ChatService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _threads => _db.collection('threads');
  CollectionReference<Map<String, dynamic>> _messages(String threadId) =>
      _threads.doc(threadId).collection('messages');

  /// Create the thread document if it does not exist and return its id
  Future<String> ensureThreadWith(String otherUserId) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final threadId = ChatThread.idFor(currentUser.uid, otherUserId);
    final ref = _threads.doc(threadId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        tx.set(ref, {
          'userA': currentUser.uid.compareTo(otherUserId) <= 0 ? currentUser.uid : otherUserId,
          'userB': currentUser.uid.compareTo(otherUserId) <= 0 ? otherUserId : currentUser.uid,
          'lastMessage': '',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    return threadId;
  }

  Stream<List<ChatThread>> threadsFor(String userId) {
    return _threads
        .where('userA', isEqualTo: userId)
        .snapshots()
        .asyncMap((snapA) async {
      final a = snapA.docs.map(ChatThread.fromDoc).toList();
      final snapB = await _threads.where('userB', isEqualTo: userId).get();
      final b = snapB.docs.map(ChatThread.fromDoc).toList();
      final all = [...a, ...b];
      all.sort((x, y) => y.updatedAt.compareTo(x.updatedAt));
      return all;
    });
  }

  Stream<List<ChatMessage>> messages(String threadId) {
    return _messages(threadId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  Future<void> sendMessage({required String threadId, required String text}) async {
    final user = FirebaseAuth.instance.currentUser!;
    final msgRef = _messages(threadId).doc();
    final threadRef = _threads.doc(threadId);

    await _db.runTransaction((tx) async {
      tx.set(msgRef, {
        'threadId': threadId,
        'senderId': user.uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(threadRef, {
        'lastMessage': text,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
