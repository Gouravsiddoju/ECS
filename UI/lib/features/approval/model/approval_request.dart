class ApprovalRequest {
  final String id;
  final String requesterName;
  final String type; // Leave, Expense, Document
  final String date;
  final String details;
  final String status;
  final Map<String, dynamic> rawData;

  ApprovalRequest({
    required this.id,
    required this.requesterName,
    required this.type,
    required this.date,
    required this.details,
    required this.status,
    this.rawData = const {},
  });

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) {
    return ApprovalRequest(
      id: json['transaction_id'],
      requesterName: json['requester_name'] ?? 'Unknown',
      type: json['transaction_type'] ?? 'General',
      date: json['request_date'] ?? '',
      details: json['details'] ?? '',
      status: json['status'] ?? 'Pending',
      rawData: json,
    );
  }
}
