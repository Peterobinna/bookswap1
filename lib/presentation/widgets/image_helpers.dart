// Cross-platform image helpers (works on Web, Android, iOS)
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Picks an image and returns a Base64 string.
/// NOTE: On Web we must call `readAsBytes()`; do NOT use dart:io File.
Future<String?> pickImageAsBase64({int imageQuality = 50}) async {
  final picker = ImagePicker();

  // `imageQuality` compresses JPEGs to keep Firestore docs small.
  final XFile? picked = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: imageQuality, // compress ~50%
  );
  if (picked == null) return null;

  final Uint8List bytes = await picked.readAsBytes(); // cross-platform
  return base64Encode(bytes);
}

/// Safely render a Base64 image. Falls back to a grey box if invalid/empty.
Widget bookCoverFromBase64(String? b64,
    {double w = 56, double h = 72, BorderRadius? radius}) {
  radius ??= BorderRadius.circular(8);
  if (b64 == null || b64.isEmpty) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: radius,
      ),
      child: const Icon(Icons.image, size: 24, color: Color(0xFF94A3B8)),
    );
  }

  try {
    final bytes = base64Decode(b64);
    return ClipRRect(
      borderRadius: radius,
      child: Image.memory(bytes, width: w, height: h, fit: BoxFit.cover),
    );
  } catch (_) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: radius,
      ),
      child: const Icon(Icons.broken_image, size: 24, color: Color(0xFF94A3B8)),
    );
  }
}
