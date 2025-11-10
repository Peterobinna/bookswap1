// lib/data/sources/swap_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/swap_model.dart';

class SwapService {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _swaps => _db.collection('swaps');
  CollectionReference<Map<String, dynamic>> get _books => _db.collection('books');

  Future<void> requestSwap({
    required String bookId,
    required String bookOwnerId,
  }) async {
    final me = FirebaseAuth.instance.currentUser;
    if (me == null) throw Exception('Not authenticated');
    if (me.uid == bookOwnerId) throw Exception('You cannot swap your own book');

    // create swap
    final swapRef = await _swaps.add({
      'bookId': bookId,
      'bookOwnerId': bookOwnerId,
      'requesterId': me.uid,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // mark book as pending
    await _books.doc(bookId).update({
      'swapState': 'pending',
      'pendingSwapId': swapRef.id,
    });
  }

  // Streams
  Stream<List<SwapModel>> outgoingOffers(String uid) {
    return _swaps
        .where('requesterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((q) => q.docs.map((d) => SwapModel.fromDoc(d)).toList());
  }

  Stream<List<SwapModel>> incomingOffers(String uid) {
    return _swaps
        .where('bookOwnerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((q) => q.docs.map((d) => SwapModel.fromDoc(d)).toList());
  }

  // Actions
  Future<void> acceptSwap(String swapId) async {
    final doc = await _swaps.doc(swapId).get();
    final s = SwapModel.fromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);

    final batch = _db.batch();
    batch.update(_swaps.doc(swapId), {
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_books.doc(s.bookId), {
      'swapState': 'accepted',
      'pendingSwapId': s.id,
    });
    await batch.commit();
  }

  Future<void> rejectSwap(String swapId) async {
    final doc = await _swaps.doc(swapId).get();
    final s = SwapModel.fromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);

    final batch = _db.batch();
    batch.update(_swaps.doc(swapId), {
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // restore book availability
    batch.update(_books.doc(s.bookId), {
      'swapState': 'available',
      'pendingSwapId': null,
    });
    await batch.commit();
  }

  Future<void> cancelMySwap(String swapId) async {
    final doc = await _swaps.doc(swapId).get();
    final s = SwapModel.fromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);

    final batch = _db.batch();
    batch.update(_swaps.doc(swapId), {
      'status': 'canceled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // restore book availability
    batch.update(_books.doc(s.bookId), {
      'swapState': 'available',
      'pendingSwapId': null,
    });
    await batch.commit();
  }
}
