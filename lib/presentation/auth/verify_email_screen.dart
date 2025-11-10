import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Gate screen that blocks access until the user's email is verified.
/// - Resend verification email
/// - Refresh status (reloads the Firebase user)
/// - Logout
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _sending = false;
  bool _reloading = false;
  String? _info;

  Future<void> _resend() async {
    setState(() {
      _sending = true;
      _info = null;
    });
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      setState(() => _info = 'Verification email re-sent. Check your inbox.');
    } catch (e) {
      setState(() => _info = 'Failed to send email: $e');
    } finally {
      setState(() => _sending = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _reloading = true;
      _info = null;
    });
    try {
      // Reload user from server to get updated emailVerified flag
      await FirebaseAuth.instance.currentUser?.reload();
      // AuthGate will rebuild via authStateChanges → if verified, it will route away.
      setState(() => _info = 'Status refreshed. If verified, you will proceed automatically.');
    } catch (e) {
      setState(() => _info = 'Failed to refresh: $e');
    } finally {
      setState(() => _reloading = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '(unknown)';

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                'A verification link was sent to:\n$email',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (_info != null)
                Text(_info!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _sending ? null : _resend,
                      child: _sending
                          ? const SizedBox(
                              height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Resend email'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reloading ? null : _refresh,
                      child: _reloading
                          ? const SizedBox(
                              height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Refresh status'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _logout, child: const Text('Logout')),
            ]),
          ),
        ),
      ),
    );
  }
}
