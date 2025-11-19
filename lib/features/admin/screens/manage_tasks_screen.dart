import 'package:flutter/material.dart';
import '../widgets/task_card.dart';

class ManageTasksScreen extends StatelessWidget {
  const ManageTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Example hardcoded tasks - replace with your data source
    final tasks = [
      {
        'title': 'Fix bugs',
        'description': 'Resolve all critical bugs by Friday',
        'assignedTo': 'John',
        'isCompleted': false,
      },
      {
        'title': 'Design UI',
        'description': 'Create mockups for new app screens',
        'assignedTo': 'Mary',
        'isCompleted': true,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Tasks')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskCard(
              title: task['title'] as String,
              description: task['description'] as String,
              assignedTo: task['assignedTo'] as String,
              isCompleted: task['isCompleted'] as bool,
            );
          },
        ),
      ),
    );
  }
}
