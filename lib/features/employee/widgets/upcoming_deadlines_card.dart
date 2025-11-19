import 'package:flutter/material.dart';

class UpcomingDeadlinesCard extends StatelessWidget {
  const UpcomingDeadlinesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text("Upcoming Deadlines"),
        subtitle: const Text("Solar Panel Layout due: Aug 5"),
      ),
    );
  }
}
