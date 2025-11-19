import 'package:flutter/material.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.notifications),
        title: const Text("New message from Admin"),
        subtitle: const Text("Please update installation progress."),
      ),
    );
  }
}
