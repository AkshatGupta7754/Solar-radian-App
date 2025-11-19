import 'package:flutter/material.dart';

class ReportsExportCard extends StatelessWidget {
  const ReportsExportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.download, color: Colors.green),
        title: const Text("Export Reports"),
        subtitle: const Text("Monthly, Attendance, Task Logs"),
        trailing: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Exported successfully!")),
            );
          },
          child: const Text("Export"),
        ),
      ),
    );
  }
}
