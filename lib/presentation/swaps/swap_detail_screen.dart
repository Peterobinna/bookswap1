// lib/presentation/swaps/swap_detail_screen.dart (example)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../chats/chats_provider.dart';
import '../chats/chat_thread_screen.dart';

class SwapDetailScreen extends StatelessWidget {
  final String ownerId;      // owner of the original listing
  final String requesterId;  // user who requested the swap
  final bool amIListingOwner;

  const SwapDetailScreen({
    super.key,
    required this.ownerId,
    required this.requesterId,
    required this.amIListingOwner,
  });

  String get otherUserId => amIListingOwner ? requesterId : ownerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Swap Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ... your swap info UI here ...
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Message'),
                    onPressed: () async {
                      final chats = context.read<ChatsProvider>();
                      final threadId = await chats.ensureThreadWith(otherUserId);
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatThreadScreen(
                              threadId: threadId,
                              otherUserId: otherUserId,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
