import 'package:solar_radian/core/models/leave_model.dart';

class LeaveService {
  final List<LeaveRequest> _leaveRequests = [];

  // Fetch all leaves for a user
  Future<List<LeaveRequest>> fetchUserLeaves(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _leaveRequests.where((leave) => leave.userId == userId).toList();
  }

  // Submit a new leave request
  Future<void> submitLeaveRequest(LeaveRequest leaveRequest) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _leaveRequests.add(leaveRequest);
  }

  // Update leave status (approve/reject)
  Future<void> updateLeaveStatus(String leaveId, LeaveStatus status) async {
    final index = _leaveRequests.indexWhere((leave) => leave.id == leaveId);
    if (index != -1) {
      _leaveRequests[index] = LeaveRequest(
        id: _leaveRequests[index].id,
        userId: _leaveRequests[index].userId,
        startDate: _leaveRequests[index].startDate,
        endDate: _leaveRequests[index].endDate,
        type: _leaveRequests[index].type,
        status: status,
        reason: _leaveRequests[index].reason,
      );
    }
  }
}
