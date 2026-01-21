class Payslip {
  final String id;
  final String month;
  final String netPay;
  final String status;
  final String? downloadUrl;

  Payslip({
    required this.id,
    required this.month,
    required this.netPay,
    required this.status,
    this.downloadUrl,
  });

  factory Payslip.fromJson(Map<String, dynamic> json) {
    return Payslip(
      id: json['id'] ?? '',
      month: json['month'] ?? '',
      netPay: json['netPay'] ?? '',
      status: json['status'] ?? '',
      downloadUrl: json['download_url'],
    );
  }
}
