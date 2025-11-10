// lib/utils/image_base64.dart
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Picks an image, compresses it via imageQuality, and returns the Base64-encoded string.
/// Returns null if the user cancels.
Future<String?> pickImageAsBase64({int imageQuality = 50}) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: imageQuality, // compress to keep Firestore document small
  );
  if (pickedFile == null) return null;

  final bytes = await File(pickedFile.path).readAsBytes();
  return base64Encode(bytes);
}
