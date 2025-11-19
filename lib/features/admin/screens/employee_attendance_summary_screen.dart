// lib/features/admin/screens/employee_attendance_summary_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/attendance_summary_model.dart';
import 'package:solar_radian/core/services/attendance_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class EmployeeAttendanceSummaryScreen extends StatefulWidget {
  const EmployeeAttendanceSummaryScreen({super.key});

  @override
  State<EmployeeAttendanceSummaryScreen> createState() =>
      _EmployeeAttendanceSummaryScreenState();
}

class _EmployeeAttendanceSummaryScreenState
    extends State<EmployeeAttendanceSummaryScreen> {
  final AttendanceService _service = AttendanceService();
  List<AttendanceSummary> _summaries = [];
  bool _loading = true;
  String? _error;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.authToken;

    if (token == null) {
      setState(() {
        _error = 'Authentication required';
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);

    try {
      final summaries = await _service.getEmployeeAttendanceSummary(
        token: token,
        month: _selectedMonth,
        year: _selectedYear,
      );

      setState(() {
        _summaries = summaries;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Failed to load summary: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildEmployeeCard(AttendanceSummary summary) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Employee Info
            Text(
              summary.employeeName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              summary.employeeEmail,
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 16),

            // Attendance Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total', summary.totalAttendance, Colors.blue),
                _buildStatItem(
                  'Approved',
                  summary.approvedAttendance,
                  Colors.green,
                ),
                _buildStatItem(
                  'Pending',
                  summary.pendingAttendance,
                  Colors.orange,
                ),
                _buildStatItem(
                  'Rejected',
                  summary.rejectedAttendance,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Attendance Rate
            LinearProgressIndicator(
              value: summary.attendanceRate / 100,
              backgroundColor: Colors.grey[300],
              color: summary.statusColor,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attendance Rate: ${summary.formattedRate}',
                  style: TextStyle(
                    color: summary.statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  summary.lastActivity,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Attendance Summary'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadSummary),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _summaries.isEmpty
          ? const Center(child: Text('No attendance data available'))
          : ListView.builder(
              itemCount: _summaries.length,
              itemBuilder: (context, index) =>
                  _buildEmployeeCard(_summaries[index]),
            ),
    );
  }
}
