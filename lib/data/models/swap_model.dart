// lib/data/models/swap_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum SwapStatus { pending, accepted, rejected, canceled }

class SwapModel {
  final String id;
  final String bookId;
  final String bookOwnerId;
  final String requesterId;
  final SwapStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SwapModel({
    required this.id,
    required this.bookId,
    required this.bookOwnerId,
    required this.requesterId,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory SwapModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final createdTs = d['createdAt'];
    final updatedTs = d['updatedAt'];
    return SwapModel(
      id: doc.id,
      bookId: d['bookId'] as String? ?? '',
      bookOwnerId: d['bookOwnerId'] as String? ?? '',
      requesterId: d['requesterId'] as String? ?? '',
      status: _statusFromString(d['status'] as String? ?? 'pending'),
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }

  static SwapStatus _statusFromString(String s) {
    switch (s) {
      case 'accepted':
        return SwapStatus.accepted;
      case 'rejected':
        return SwapStatus.rejected;
      case 'canceled':
        return SwapStatus.canceled;
      default:
        return SwapStatus.pending;
    }
  }

  Map<String, dynamic> toMap() => {
        'bookId': bookId,
        'bookOwnerId': bookOwnerId,
        'requesterId': requesterId,
        'status': status.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
