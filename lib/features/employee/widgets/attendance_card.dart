//lib/features/employee/widgets/attendance_card.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/models/attendance_model.dart';
import 'package:intl/intl.dart';

class AttendanceCard extends StatelessWidget {
  final AttendanceModel? latest;

  const AttendanceCard({Key? key, this.latest}) : super(key: key);

  String _fmt(DateTime? dt) {
    if (dt == null) return '-';
    return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    // if you stored string, parse before formatting
  }

  @override
  Widget build(BuildContext context) {
    if (latest == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: const Text('No attendance today'),
          subtitle: const Text('Tap to mark attendance'),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: latest!.imageUrl != null
            ? Image.network(
                latest!.imageUrl!,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
              )
            : const Icon(Icons.camera_alt),
        title: Text(latest!.placeName ?? 'Unknown place'),
        subtitle: Text(
          'Status: ${latest!.status ?? 'pending'}\nMarked: ${_fmt(latest!.markedAt)}',
        ),
      ),
    );
  }
}
