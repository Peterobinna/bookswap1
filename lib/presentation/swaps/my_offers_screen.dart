// lib/presentation/swaps/my_offers_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/swap_model.dart';
import 'swaps_provider.dart';
import 'offers_screen.dart';

class MyOffersScreen extends StatelessWidget {
  const MyOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SwapsProvider>();
    final items = provider.outgoing;

    if (items.isEmpty) {
      return const Center(child: Text('No offers sent.'));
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
      return TextButton(
        onPressed: () => provider.cancel(s.id),
        child: const Text('Cancel'),
      );
    }

    return Text(
      s.status.name.toUpperCase(),
      style: const TextStyle(fontWeight: FontWeight.w600),
    );
  }
}
