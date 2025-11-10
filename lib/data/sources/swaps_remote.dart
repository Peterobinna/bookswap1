import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/swap_model.dart';

/// Handles creating/updating swaps and providing live streams.
class SwapsRemote {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _swaps =>
      _db.collection('swaps');

  /// Create a swap request for a given book.
  Future<void> createSwap({
    required String bookId,
    required String bookOwnerId,
  }) async {
    final uid = _auth.currentUser!.uid;
    final now = FieldValue.serverTimestamp();

    // Prevent self-swaps (owner requesting own book)
    if (uid == bookOwnerId) {
      throw Exception("You can't swap your own book.");
    }

    await _swaps.add({
      'bookId': bookId,
      'bookOwnerId': bookOwnerId,
      'requesterId': uid,
      'status': 'Pending',
      'createdAt': now,
      'updatedAt': now,
    });
  }

  /// Owner updates the swap status to Accepted/Rejected,
  /// requester can Cancel (optional).
  Future<void> updateStatus({
    required String swapId,
    required String newStatus, // Accepted | Rejected | Cancelled
  }) async {
    await _swaps.doc(swapId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// My Offers = swaps I requested.
  Stream<List<SwapModel>> streamMyOffers() {
    final uid = _auth.currentUser!.uid;
    return _swaps
        .where('requesterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SwapModel.fromDoc(d)).toList());
  }

  /// Incoming Offers = swaps where I own the book.
  Stream<List<SwapModel>> streamIncomingOffers() {
    final uid = _auth.currentUser!.uid;
    return _swaps
        .where('bookOwnerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SwapModel.fromDoc(d)).toList());
  }
}
