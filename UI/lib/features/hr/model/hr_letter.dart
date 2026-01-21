class HRLetterRequest {
  final String id;
  final String type;
  final String date;
  final String status;
  final String? downloadUrl;

  HRLetterRequest({
    required this.id,
    required this.type,
    required this.date,
    required this.status,
    this.downloadUrl,
  });

  factory HRLetterRequest.fromJson(Map<String, dynamic> json) {
    return HRLetterRequest(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'Pending',
      downloadUrl: json['download_url'],
    );
  }
}

class HRLetterType {
  final String id;
  final String name;

  HRLetterType({required this.id, required this.name});

  factory HRLetterType.fromJson(Map<String, dynamic> json) {
    return HRLetterType(
      id: json['id'],
      name: json['name'],
    );
  }
}
