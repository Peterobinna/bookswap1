// in your book card file (e.g., lib/presentation/books/book_card.dart)
import 'package:flutter/material.dart';
import '../../data/models/book_model.dart';
import '../widgets/swap_button.dart';

class BookCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  const BookCard({super.key, required this.book, this.onDelete, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.menu_book)),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(book.author),
        trailing: SizedBox(
          width: 110,
          child: SwapButton(
            bookId: book.id,
            ownerId: book.ownerId,
            swapState: book.swapState, // <- drives the label + disabled state
          ),
        ),
        onTap: onEdit,
      ),
    );
  }
}
