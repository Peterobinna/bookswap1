// lib/presentation/widgets/swap_button.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../data/sources/swap_service.dart';

class SwapButton extends StatelessWidget {
  final String bookId;
  final String ownerId;
  final String? swapState; // 'available' | 'pending' | 'accepted'

  const SwapButton({
    super.key,
    required this.bookId,
    required this.ownerId,
    this.swapState,
  });

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser?.uid;

    final disabled = me == null ||
        me == ownerId ||
        (swapState == 'pending' || swapState == 'accepted');

    final label = switch (swapState) {
      'accepted' => 'Accepted',
      'pending' => 'Pending',
      _ => 'Swap',
    };

    return ElevatedButton(
      onPressed: disabled
          ? null
          : () async {
              await SwapService().requestSwap(
                bookId: bookId,
                bookOwnerId: ownerId,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Swap requested')),
                );
              }
            },
      child: Text(label),
    );
  }
}
