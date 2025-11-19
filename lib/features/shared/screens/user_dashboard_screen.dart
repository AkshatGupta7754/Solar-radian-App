import 'package:flutter/material.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome, User!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Example card: User Tasks
            Card(
              child: ListTile(
                leading: const Icon(Icons.task),
                title: const Text('My Tasks'),
                subtitle: const Text('5 pending tasks'),
                onTap: () {
                  // TODO: Navigate to user tasks screen
                },
              ),
            ),
            const SizedBox(height: 12),

            // Example card: Notifications
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications),
                title: const Text('Notifications'),
                subtitle: const Text('3 new notifications'),
                onTap: () {
                  // TODO: Navigate to notifications screen
                },
              ),
            ),

            const SizedBox(height: 12),

            // Example card: Profile info
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Profile'),
                subtitle: const Text('View and edit your profile'),
                onTap: () {
                  // TODO: Navigate to profile screen
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
