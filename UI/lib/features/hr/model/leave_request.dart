class LeaveRequest {
  final String? id;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String status; // Pending, Approved, Rejected
  final int days;

  LeaveRequest({
    this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.days,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['transaction_id'],
      leaveType: json['leave_type_id'] ?? 'Unknown',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      status: json['status'] ?? 'Pending',
      days: json['duration'] ?? 0,
    );
  }
}

class LeaveBalance {
  final String type;
  final int balance;
  final int booked;

  LeaveBalance({required this.type, required this.balance, required this.booked});
}
