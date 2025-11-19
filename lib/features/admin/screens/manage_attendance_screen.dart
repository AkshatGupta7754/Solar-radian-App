// lib/features/admin/screens/manage_attendance_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/attendance_model.dart';
import 'package:solar_radian/core/services/attendance_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/admin/widgets/attendance_overview_card.dart';

class ManageAttendanceScreen extends StatefulWidget {
  const ManageAttendanceScreen({Key? key}) : super(key: key);

  @override
  State<ManageAttendanceScreen> createState() => _ManageAttendanceScreenState();
}

class _ManageAttendanceScreenState extends State<ManageAttendanceScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  List<AttendanceModel> _attendanceList = [];
  Map<String, int> _stats = {
    'total': 0,
    'approved': 0,
    'pending': 0,
    'rejected': 0,
  };
  bool _loading = true;
  String _currentFilter = 'All';
  final List<String> _filterOptions = [
    'All',
    'Pending',
    'Approved',
    'Rejected',
  ];

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  // In your _loadAttendance method, add isAdmin: true
  Future<void> _loadAttendance() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.authToken;

    if (token == null) {
      setState(() => _loading = false);
      return;
    }

    setState(() => _loading = true);

    try {
      final attendance = await _attendanceService.getAllAttendance(
        token: token,
        isAdmin: true, // ← ADD THIS: true for admin screen
      );
      final stats = await _attendanceService.getAttendanceStats(token: token);

      setState(() {
        _attendanceList = attendance;
        _stats = stats;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading attendance: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  List<AttendanceModel> get _filteredAttendance {
    if (_currentFilter == 'All') return _attendanceList;
    return _attendanceList
        .where(
          (attendance) =>
              attendance.status?.toLowerCase() == _currentFilter.toLowerCase(),
        )
        .toList();
  }

  Future<void> _approveAttendance(int id) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.authToken;

    if (token == null) return;

    try {
      final success = await _attendanceService.approveAttendance(id, token);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attendance approved successfully')),
        );
        _loadAttendance();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error approving: $e')));
    }
  }

  Future<void> _rejectAttendance(int id) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.authToken;

    if (token == null) return;

    try {
      final success = await _attendanceService.rejectAttendance(id, token);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attendance rejected successfully')),
        );
        _loadAttendance();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error rejecting: $e')));
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) =>
          Dialog(child: Image.network(imageUrl, fit: BoxFit.contain)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Attendance'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAttendance,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Statistics Overview
                AttendanceOverviewCard(
                  total: _stats['total'] ?? 0,
                  approved: _stats['approved'] ?? 0,
                  pending: _stats['pending'] ?? 0,
                  rejected: _stats['rejected'] ?? 0,
                ),

                // Filter Chips
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filterOptions.map((filter) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FilterChip(
                            label: Text(filter),
                            selected: _currentFilter == filter,
                            onSelected: (selected) {
                              setState(() => _currentFilter = filter);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Attendance List
                Expanded(
                  child: _filteredAttendance.isEmpty
                      ? const Center(child: Text('No attendance records found'))
                      : ListView.builder(
                          itemCount: _filteredAttendance.length,
                          itemBuilder: (context, index) {
                            final attendance = _filteredAttendance[index];
                            return _buildAttendanceCard(attendance);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildAttendanceCard(AttendanceModel attendance) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with employee name and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    attendance.employeeName ?? 'Unknown Employee',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    attendance.statusFormatted,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: attendance.statusColor,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Location and time
            if (attendance.placeName != null)
              Text('📍 ${attendance.formattedPlaceName}'),
            if (attendance.latitude != null && attendance.longitude != null)
              Text(
                '🌐 ${attendance.latitude!.toStringAsFixed(4)}, ${attendance.longitude!.toStringAsFixed(4)}',
                style: const TextStyle(fontSize: 12),
              ),
            if (attendance.markedAt != null)
              Text(
                '🕒 ${attendance.formattedDate} - ${attendance.formattedTime}',
              ),

            // Image preview
            if (attendance.imageUrl != null && attendance.imageUrl!.isNotEmpty)
              Column(
                children: [
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showImageDialog(attendance.imageUrl!),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(attendance.imageUrl!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            // Action buttons for pending records
            if (attendance.canApproveReject)
              Column(
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _approveAttendance(attendance.id!),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Approve'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _rejectAttendance(attendance.id!),
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Reject'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
