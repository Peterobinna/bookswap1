// lib/presentation/widgets/book_card_base64.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/models/book_model.dart';

class BookCardBase64 extends StatelessWidget {
  const BookCardBase64({
    super.key,
    required this.book,
    this.onSwap,
    this.onEdit,
    this.onDelete, VoidCallback? onTap,
  });

  final BookModel book;
  final VoidCallback? onSwap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    Widget cover() {
      final s = book.coverBase64 ?? '';
      if (s.isNotEmpty) {
        try {
          // Strip a possible "data:image/*;base64," header if present
          final pure = s.contains(',')
              ? s.substring(s.indexOf(',') + 1)
              : s;
          final bytes = base64Decode(pure);
          return Image.memory(bytes, width: 48, height: 64, fit: BoxFit.cover);
        } catch (_) {
          // fall through to placeholder
        }
      }
      return Container(
        width: 48,
        height: 64,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image, size: 24),
      );
    }

    final createdText = _relativeTime(book.createdAt?.toDate());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: cover(),
        ),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.author, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [
                _conditionChip(book.condition),
                const SizedBox(width: 8),
                if (createdText != null)
                  Text(
                    createdText,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
              ],
            )
          ],
        ),
        trailing: onSwap == null
            ? null
            : ElevatedButton(
                onPressed: onSwap,
                child: const Text('Swap'),
              ),
        onTap: onEdit,
        onLongPress: onDelete,
      ),
    );
  }

  static Widget _conditionChip(String condition) {
    Color c;
    switch (condition.toLowerCase()) {
      case 'new':
        c = Colors.green.shade100;
        break;
      case 'like new':
        c = Colors.blue.shade100;
        break;
      default:
        c = Colors.orange.shade100;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        condition,
        style: const TextStyle(fontSize: 11),
      ),
    );
  }

  static String? _relativeTime(DateTime? dt) {
    if (dt == null) return null;
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }
}
