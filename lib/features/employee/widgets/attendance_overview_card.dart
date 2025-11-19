//lib/features/employee/widgets/attendance_overview_card.dart
import 'package:flutter/material.dart';

class AttendanceOverviewCard extends StatelessWidget {
  final int total;
  final int approved;
  final int pending;
  final int rejected;

  const AttendanceOverviewCard({
    Key? key,
    required this.total,
    required this.approved,
    required this.pending,
    required this.rejected,
  }) : super(key: key);

  Widget _buildStatItem(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Attendance Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatItem('Total', total, Colors.black87),
                _buildStatItem('Approved', approved, Colors.green),
                _buildStatItem('Pending', pending, Colors.orange),
                _buildStatItem('Rejected', rejected, Colors.redAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
