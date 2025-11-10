// lib/data/models/book_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String swapFor;
  final String condition; // 'New' | 'Like New' | 'Good' | 'Used'
  final String coverBase64;
  final String ownerId;
  final String ownerName;

  /// swap fields
  final String swapState; // 'available' | 'pending' | 'accepted'
  final String? pendingSwapId;

  /// timestamps
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  DateTime? get createdAtDate => createdAt?.toDate();

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.swapFor,
    required this.condition,
    required this.coverBase64,
    required this.ownerId,
    required this.ownerName,
    required this.swapState,
    this.pendingSwapId,
    this.createdAt,
    this.updatedAt,
  });

  factory BookModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return BookModel(
      id: doc.id,
      title: (d['title'] ?? '') as String,
      author: (d['author'] ?? '') as String,
      swapFor: (d['swapFor'] ?? '') as String,
      condition: (d['condition'] ?? 'Used') as String,
      coverBase64: (d['coverBase64'] ?? '') as String,
      ownerId: (d['ownerId'] ?? '') as String,
      ownerName: (d['ownerName'] ?? '') as String,
      swapState: (d['swapState'] ?? 'available') as String,
      pendingSwapId: d['pendingSwapId'] as String?,
      createdAt: d['createdAt'] as Timestamp?,
      updatedAt: d['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMapForCreate() {
    return {
      'title': title,
      'author': author,
      'swapFor': swapFor,
      'condition': condition,
      'coverBase64': coverBase64,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'swapState': swapState, // default 'available'
      'pendingSwapId': pendingSwapId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toMapForUpdate() {
    return {
      'title': title,
      'author': author,
      'swapFor': swapFor,
      'condition': condition,
      'coverBase64': coverBase64,
      'swapState': swapState,
      'pendingSwapId': pendingSwapId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
