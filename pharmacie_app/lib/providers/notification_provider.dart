// lib/providers/notification_provider.dart
import 'package:flutter/foundation.dart';

class NotificationItem {
  final String title;
  final String message;
  final DateTime date;
  NotificationItem(this.title, this.message, this.date);
}

class NotificationProvider extends ChangeNotifier {
  final List<NotificationItem> items = [];

  void push(String title, String message) {
    items.insert(0, NotificationItem(title, message, DateTime.now()));
    notifyListeners();
  }

  int get count => items.length;
  void clear() { items.clear(); notifyListeners(); }
}