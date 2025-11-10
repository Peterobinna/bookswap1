// lib/data/sources/books_remote.dart
// DATA SOURCE: all Firestore calls for the Books collection (Base64 images).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/book_model.dart';

class BooksRemote {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _books =>
      _db.collection('books');

  /// Create a new book (Base64 already prepared by the form).
  Future<void> createBook({
    required String title,
    required String author,
    required String swapFor,
    required String condition,
    required String coverBase64,
  }) async {
    final uid = _auth.currentUser!.uid;
    final now = FieldValue.serverTimestamp();

    await _books.add({
      'title': title,
      'author': author,
      'swapFor': swapFor,
      'condition': condition,
      'coverBase64': coverBase64,  // <-- store inline
      'ownerId': uid,
      'ownerName': _auth.currentUser?.email,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  /// Update an existing book.
  Future<void> updateBook(String bookId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _books.doc(bookId).update(data);
  }

  /// Delete a book.
  Future<void> deleteBook(BookModel book) async {
    await _books.doc(book.id).delete();
  }

  /// Live stream of *all* books (Browse tab).
  Stream<List<BookModel>> streamAllBooks() {
    return _books.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => BookModel.fromDoc(d)).toList(),
        );
  }

  /// Live stream of current user's books (My Listings tab).
  Stream<List<BookModel>> streamMyBooks() {
    final uid = _auth.currentUser!.uid;
    return _books
        .where('ownerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => BookModel.fromDoc(d)).toList());
  }
}
