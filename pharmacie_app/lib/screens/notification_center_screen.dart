// lib/screens/notification_center_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notif = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications"), actions: [
        IconButton(onPressed: notif.clear, icon: const Icon(Icons.delete_sweep))
      ]),
      body: ListView.builder(
        itemCount: notif.items.length,
        itemBuilder: (context, i) {
          final n = notif.items[i];
          return ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(n.title),
            subtitle: Text(n.message),
            trailing: Text("${n.date.hour}:${n.date.minute.toString().padLeft(2, '0')}"),
          );
        },
      ),
    );
  }
}