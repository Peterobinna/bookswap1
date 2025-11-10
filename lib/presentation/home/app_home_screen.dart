// lib/presentation/home/app_home_screen.dart
import 'package:flutter/material.dart';
import '../books/browse_listings_screen.dart';
import '../books/my_listings_screen.dart';

// NEW:
import '../chats/chats_screen.dart';
import '../settings/settings_screen.dart';

class AppHomeScreen extends StatefulWidget {
  const AppHomeScreen({super.key});
  @override
  State<AppHomeScreen> createState() => _AppHomeScreenState();
}

class _AppHomeScreenState extends State<AppHomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = const [
      BrowseListingsScreen(),
      MyListingsScreen(uid: '',),
      ChatsScreen(),      // NEW
      SettingsScreen(),   // NEW
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('BookSwap')),
      body: screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Browse'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'My Listings'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
