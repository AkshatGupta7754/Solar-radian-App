import 'package:flutter/material.dart';

class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.task, color: Colors.deepPurple),
        title: const Text("Tasks Summary"),
        subtitle: const Text("25 Assigned • 12 Completed • 13 Pending"),
      ),
    );
  }
}
