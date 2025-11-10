// lib/presentation/swaps/outgoing_offers_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'swaps_provider.dart';

class OutgoingOffersScreen extends StatelessWidget {
  const OutgoingOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<SwapsProvider>().outgoing;

    return Scaffold(
      appBar: AppBar(title: const Text('Outgoing Offers')),
      body: items.isEmpty
          ? const Center(child: Text('No outgoing offers.'))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final s = items[i];
                return ListTile(
                  leading: const Icon(Icons.send),
                  title: Text('To (owner): ${s.ownerId}'),
                  subtitle: Text('Book: ${s.bookId}\nStatus: ${s.status.name}'),
                );
              },
            ),
    );
  }
}
