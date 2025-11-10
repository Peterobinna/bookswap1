import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  final String id;
  final String userA;
  final String userB;
  final String lastMessage;
  final DateTime updatedAt;

  ChatThread({
    required this.id,
    required this.userA,
    required this.userB,
    required this.lastMessage,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'userA': userA,
        'userB': userB,
        'lastMessage': lastMessage,
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory ChatThread.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ChatThread(
      id: doc.id,
      userA: d['userA'] as String,
      userB: d['userB'] as String,
      lastMessage: (d['lastMessage'] as String?) ?? '',
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Deterministic thread id for a pair (uid1, uid2)
  static String idFor(String uid1, String uid2) {
    final a = [uid1, uid2]..sort();
    return '${a[0]}_${a[1]}';
  }
}