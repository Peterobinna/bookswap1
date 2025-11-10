// lib/presentation/swaps/incoming_offers_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/swap_model.dart';
import 'swaps_provider.dart';
import 'offers_screen.dart';

class IncomingOffersScreen extends StatelessWidget {
  const IncomingOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SwapsProvider>();
    final items = provider.incoming;

    if (items.isEmpty) {
      return const Center(child: Text('No incoming offers.'));
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemBuilder: (context, i) {
        final s = items[i];
        return SwapTile(
          swap: s,
          trailing: _actions(context, s),
        );
      },
    );
  }

  Widget _actions(BuildContext context, SwapModel s) {
    final provider = context.read<SwapsProvider>();

    if (s.status == SwapStatus.pending) {
      return Wrap(
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: () => provider.reject(s.id),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () => provider.accept(s.id),
            child: const Text('Accept'),
          ),
        ],
      );
    }

    return Text(
      s.status.name.toUpperCase(),
      style: const TextStyle(fontWeight: FontWeight.w600),
    );
  }
}
