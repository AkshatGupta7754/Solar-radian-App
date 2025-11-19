import 'package:flutter/material.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  final List<Map<String, String>> tasks = const [
    {'title': 'Submit Report', 'status': 'In Progress'},
    {'title': 'Client Follow-up', 'status': 'Completed'},
    {'title': 'Inventory Update', 'status': 'Pending'},
  ];

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'Pending':
        return Colors.red;
      case 'In Progress':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.task),
              title: Text(task['title']!),
              trailing: Text(
                task['status']!,
                style: TextStyle(
                  color: _getStatusColor(task['status']!),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
