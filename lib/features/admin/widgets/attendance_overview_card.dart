//lib/features/admin/widgets/attendance_overview_card.dart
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

  Widget _tile(String label, int value) => Column(
    children: [
      Text(
        '$value',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      Text(label),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _tile('Total', total),
            _tile('Approved', approved),
            _tile('Pending', pending),
            _tile('Rejected', rejected),
          ],
        ),
      ),
    );
  }
}
