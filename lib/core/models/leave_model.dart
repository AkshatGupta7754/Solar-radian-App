enum LeaveType { sick, casual, unpaid }

enum LeaveStatus { pending, approved, rejected }

class LeaveRequest {
  final String id;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final LeaveType type;
  final LeaveStatus status;
  final String reason;

  LeaveRequest({
    required this.id,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.type,
    this.status = LeaveStatus.pending,
    required this.reason,
  });
}
