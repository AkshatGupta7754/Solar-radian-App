import 'package:flutter/material.dart';

class LeaveRequestCard extends StatelessWidget {
  const LeaveRequestCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text("Request Leave"),
        trailing: ElevatedButton(
          child: const Text("Apply"),
          onPressed: () {
            // Show leave form or screen
          },
        ),
      ),
    );
  }
}
