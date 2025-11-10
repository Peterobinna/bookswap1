// lib/presentation/swaps/offers_screen.dart
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/swap_model.dart';
import 'swaps_provider.dart';
import 'incoming_offers_screen.dart';
import 'my_offers_screen.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SwapsProvider()..start(),
      child: const DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: TabBarAppBar(),
          body: TabBarView(
            children: [
              MyOffersScreen(),
              IncomingOffersScreen(),
            ],
          ),
        ),
      ),
    );
  }
}

class TabBarAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TabBarAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Offers'),
      bottom: const TabBar(
        tabs: [
          Tab(text: 'My Offers'),
          Tab(text: 'Incoming'),
        ],
      ),
    );
  }
}

/// Optional shared tile that shows book info (title/author/cover).
class SwapTile extends StatelessWidget {
  final SwapModel swap;
  final Widget trailing;
  const SwapTile({super.key, required this.swap, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final bookRef =
        FirebaseFirestore.instance.collection('books').doc(swap.bookId);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: bookRef.snapshots(),
      builder: (context, snap) {
        final d = snap.data?.data() ?? {};
        final title = (d['title'] as String?) ?? 'Unknown';
        final by = (d['author'] as String?) ?? '';
        final b64 = (d['coverBase64'] as String?) ?? '';

        Widget leading;
        if (b64.isEmpty) {
          leading = const CircleAvatar(child: Icon(Icons.book));
        } else {
          try {
            final bytes = base64Decode(b64);
            leading = CircleAvatar(backgroundImage: MemoryImage(bytes));
          } catch (_) {
            leading = const CircleAvatar(child: Icon(Icons.book));
          }
        }

        return ListTile(
          leading: leading,
          title: Text(title),
          subtitle: Text(by.isEmpty ? '' : 'By $by'),
          trailing: trailing,
        );
      },
    );
  }
}
