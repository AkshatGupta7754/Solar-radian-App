import 'package:flutter/material.dart';

class ManageLeavesScreen extends StatelessWidget {
  const ManageLeavesScreen({super.key});

  // Dummy leave data for demonstration
  final List<Map<String, dynamic>> leaveRequests = const [
    {
      'employeeName': 'Alice Sharma',
      'date': '2025-07-29',
      'reason': 'Medical',
      'status': 'Pending',
    },
    {
      'employeeName': 'Rahul Verma',
      'date': '2025-07-27',
      'reason': 'Family Event',
      'status': 'Approved',
    },
    {
      'employeeName': 'Neha Joshi',
      'date': '2025-07-26',
      'reason': 'Personal',
      'status': 'Rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Leave Requests")),
      body: ListView.builder(
        itemCount: leaveRequests.length,
        padding: const EdgeInsets.all(16.0),
        itemBuilder: (context, index) {
          final leave = leaveRequests[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              title: Text(leave['employeeName']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date: ${leave['date']}'),
                  Text('Reason: ${leave['reason']}'),
                  Text('Status: ${leave['status']}'),
                ],
              ),
              trailing: leave['status'] == 'Pending'
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () {
                            // TODO: Approve leave (update service)
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            // TODO: Reject leave (update service)
                          },
                        ),
                      ],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
