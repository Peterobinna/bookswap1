// lib/presentation/books/image_helpers.dart
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';

/// Picks an image and returns a Base64 string (works on Web, Android, iOS).
/// For Web we must use XFile.readAsBytes(); do NOT use dart:io File.
Future<String?> pickImageAsBase64() async {
  final picker = ImagePicker();

  final XFile? picked = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 50, // compress a bit to keep Firestore docs small
  );
  if (picked == null) return null;

  // Use XFile.readAsBytes() on all platforms (works on web too)
  final bytes = await picked.readAsBytes();
  return base64Encode(bytes);
}
