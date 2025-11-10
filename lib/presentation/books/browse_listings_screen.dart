// lib/presentation/books/browse_listings_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../data/models/book_model.dart';
import '../../theme/app_theme.dart';
import '../widgets/book_card_base64.dart';
import 'book_form_screen.dart';

class BrowseListingsScreen extends StatelessWidget {
  const BrowseListingsScreen({super.key});

  Stream<List<BookModel>> _streamAll() {
    return FirebaseFirestore.instance
        .collection('books')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => BookModel.fromDoc(d)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Browse Listings')),
      body: StreamBuilder<List<BookModel>>(
        stream: _streamAll(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? const <BookModel>[];
          if (items.isEmpty) {
            return const Center(child: Text('No books yet. Be the first to post!'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final b = items[i];
              return BookCardBase64(
                book: b,
                // Placeholder: real Swap comes later
                onSwap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Swap coming soon…')),
                ),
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
