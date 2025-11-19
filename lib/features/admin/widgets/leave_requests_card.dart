import 'package:flutter/material.dart';

class LeaveRequestsCard extends StatelessWidget {
  const LeaveRequestsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event_busy, color: Colors.orange),
        title: const Text("Pending Leave Requests"),
        trailing: const Text("4", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
