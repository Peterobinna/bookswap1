import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true; // local simulation only
  bool get notificationsEnabled => _notificationsEnabled;

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}