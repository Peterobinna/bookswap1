// lib/presentation/books/book_form_screen.dart
import 'dart:convert';

import 'package:bookswap/presentation/books/image_helpers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/models/book_model.dart';
import '../widgets/image_helpers.dart' hide pickImageAsBase64; // pickImageAsBase64()

class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.existing});

  /// When provided, we’re editing an existing book.
  final BookModel? existing;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _swapFor = TextEditingController();

  /// Default condition
  String _condition = 'New';

  /// Holds existing or newly picked Base64 image
  String _coverBase64 = '';

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title ?? '';
      _author.text = e.author ?? '';
      _swapFor.text = e.swapFor ?? '';
      _condition = e.condition ?? 'New';
      _coverBase64 = e.coverBase64 ?? '';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _swapFor.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final b64 = await pickImageAsBase64();
    if (b64 != null) {
      setState(() => _coverBase64 = b64);
    }
  }

  Future<void> _saveBook() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in first.')),
      );
      return;
    }

    if (_title.text.trim().isEmpty || _author.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and Author are required.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final data = {
        'title': _title.text.trim(),
        'author': _author.text.trim(),
        'swapFor': _swapFor.text.trim(),
        'condition': _condition,
        'coverBase64': _coverBase64, // <-- IMPORTANT
        'ownerId': user.uid,
        'ownerName': user.email,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.existing == null || (widget.existing?.id == null)) {
        await FirebaseFirestore.instance.collection('books').add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance
            .collection('books')
            .doc(widget.existing!.id)
            .update(data);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _coverPreview() {
    if (_coverBase64.isEmpty) {
      return Container(
        width: 140,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.image, size: 40),
      );
    }
    try {
      final bytes = base64Decode(_coverBase64);
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          bytes,
          width: 140,
          height: 180,
          fit: BoxFit.cover,
        ),
      );
    } catch (_) {
      // If decoding fails, show placeholder
      return Container(
        width: 140,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.broken_image, size: 40),
      );
    }
  }

  Widget _conditionChip(String value) {
    final selected = _condition == value;
    return ChoiceChip(
      label: Text(value),
      selected: selected,
      onSelected: (_) => setState(() => _condition = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Book' : 'Post a Book'),
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _coverPreview(),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Pick Cover'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _coverBase64.isEmpty
                          ? 'No image selected'
                          : 'Image selected',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Book Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _author,
              decoration: const InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _swapFor,
              decoration: const InputDecoration(
                labelText: 'Swap For',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            Text('Condition', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _conditionChip('New'),
                _conditionChip('Like New'),
                _conditionChip('Good'),
                _conditionChip('Used'),
              ],
            ),

            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _saveBook,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Post'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
