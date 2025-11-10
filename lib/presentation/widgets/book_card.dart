import 'package:flutter/material.dart';
import '../data/models/book_model.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final Widget? trailing;
  const BookCard({super.key, required this.book, this.trailing});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(backgroundImage: NetworkImage(book.imageUrl)),
      title: Text(book.title),
      subtitle: Text('${book.author} • ${book.condition}'),
      trailing: trailing,
    );
  }
}
