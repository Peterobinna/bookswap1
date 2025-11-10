import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final sp = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null) _ProfileCard(user: user),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Enable notifications (local demo)'),
            subtitle: const Text('Simulated toggle — no remote push config required.'),
            value: sp.notificationsEnabled,
            onChanged: sp.toggleNotifications,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.mark_email_read_outlined),
            title: const Text('Resend verification email'),
            subtitle: const Text('Visible if your email is not yet verified.'),
            enabled: user != null && !(user.emailVerified),
            onTap: () async {
              try {
                await user?.sendEmailVerification();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Verification email sent.')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh_outlined),
            title: const Text('Refresh verification status'),
            onTap: () async {
              await user?.reload();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Verified: ${FirebaseAuth.instance.currentUser?.emailVerified == true}')),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final User user;
  const _ProfileCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 24, child: Icon(Icons.person)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.email ?? 'No email', style: Theme.of(context).textTheme.titleMedium),
                      Text('UID: ${user.uid}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  label: Text(user.emailVerified ? 'Verified' : 'Not Verified'),
                  avatar: Icon(user.emailVerified ? Icons.verified : Icons.error_outline, size: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
