import 'package:flutter/material.dart';

class TaskStatsCard extends StatelessWidget {
  const TaskStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text("Task Completion"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Completed: 60%"),
            LinearProgressIndicator(value: 0.6),
          ],
        ),
      ),
    );
  }
}
