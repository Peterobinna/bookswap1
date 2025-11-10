import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/chat_thread.dart';
import 'chats_provider.dart';
import 'chat_thread_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: StreamBuilder<List<ChatThread>>(
        stream: provider.threads(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No conversations yet'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = items[i];
              final me = provider.currentUserId;
              final other = t.userA == me ? t.userB : t.userA;
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.chat_bubble_outline)),
                title: Text(other), // Replace with username lookup if you have profiles collection
                subtitle: Text(t.lastMessage.isEmpty ? 'Say hi 👋🏽' : t.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatThreadScreen(threadId: t.id, otherUserId: other),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}