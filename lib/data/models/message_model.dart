// lib/data/models/message_model.dart
class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'senderId': senderId,
        'text': text,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  static Message fromMap(Map<String, dynamic> m) => Message(
        id: m['id'],
        senderId: m['senderId'],
        text: m['text'],
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] ?? 0),
      );
}
