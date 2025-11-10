import 'package:cloud_firestore/cloud_firestore.dart';

class SwapService {
  final FirebaseFirestore _db;
  SwapService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  /// Collection helpers
  CollectionReference<Map<String, dynamic>> get _swaps => _db.collection('swaps');

  /// Accept a swap (only listing owner should be able to do this)
  Future<void> acceptSwap({required String swapId, required String currentUserId}) async {
    final swapRef = _swaps.doc(swapId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(swapRef);
      if (!snap.exists) throw StateError('Swap not found');
      final data = snap.data()!;

      // Guards
      final String ownerId = data['ownerId'] as String; // owner of the original listing
      final String status = (data['status'] as String).toLowerCase();
      if (ownerId != currentUserId) {
        throw StateError('Only the listing owner can accept the swap.');
      }
      if (status != 'pending') {
        throw StateError('Only PENDING swaps can be accepted.');
      }

      tx.update(swapRef, {
        'status': 'accepted',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Optional: mark related listing as reserved/hidden
      final listingRef = _db.collection('listings').doc(data['bookId'] as String);
      tx.update(listingRef, {
        'isReserved': true,
        'reservedBy': data['requesterId'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Reject a swap (only listing owner)
  Future<void> rejectSwap({required String swapId, required String currentUserId}) async {
    final swapRef = _swaps.doc(swapId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(swapRef);
      if (!snap.exists) throw StateError('Swap not found');
      final data = snap.data()!;

      final String ownerId = data['ownerId'] as String;
      final String status = (data['status'] as String).toLowerCase();
      if (ownerId != currentUserId) {
        throw StateError('Only the listing owner can reject the swap.');
      }
      if (status != 'pending') {
        throw StateError('Only PENDING swaps can be rejected.');
      }

      tx.update(swapRef, {
        'status': 'rejected',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Optional: free the listing
      final listingRef = _db.collection('listings').doc(data['bookId'] as String);
      tx.update(listingRef, {
        'isReserved': false,
        'reservedBy': null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Cancel a swap (only requester)
  Future<void> cancelSwap({required String swapId, required String currentUserId}) async {
    final swapRef = _swaps.doc(swapId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(swapRef);
      if (!snap.exists) throw StateError('Swap not found');
      final data = snap.data()!;

      final String requesterId = data['requesterId'] as String;
      final String status = (data['status'] as String).toLowerCase();
      if (requesterId != currentUserId) {
        throw StateError('Only the requester can cancel the swap.');
      }
      if (status != 'pending') {
        throw StateError('Only PENDING swaps can be cancelled.');
      }

      tx.update(swapRef, {
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Optional: free the listing
      final listingRef = _db.collection('listings').doc(data['bookId'] as String);
      tx.update(listingRef, {
        'isReserved': false,
        'reservedBy': null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}