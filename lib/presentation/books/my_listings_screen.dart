// lib/presentation/books/my_listings_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../data/models/book_model.dart';
import '../widgets/book_card_base64.dart';
import 'book_form_screen.dart';

class MyListingsScreen extends StatelessWidget {
  final String uid; // required

  const MyListingsScreen({super.key, required this.uid});

  Stream<List<BookModel>> _streamMine() {
    return FirebaseFirestore.instance
        .collection('books')
        .where('ownerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => BookModel.fromDoc(d)).toList());
  }

  Future<void> _delete(BookModel b) async {
    await FirebaseFirestore.instance.collection('books').doc(b.id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: StreamBuilder<List<BookModel>>(
        stream: _streamMine(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? const <BookModel>[];
          if (items.isEmpty) {
            return const Center(child: Text('You have no listings. Tap + to post a book.'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final b = items[i];
              return BookCardBase64(
                book: b,
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BookFormScreen(existing: b)),
                ),
                onDelete: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete listing?'),
                      content: const Text('This will remove the book document.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (ok == true) await _delete(b);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
