class Employee {
  final String id;
  final String name;
  final String email;
  final String position;
  final String department;
  final String joiningDate;
  final String avatarUrl;
  final Map<String, dynamic>? salaryInfo;
  final String? dob;
  final String? gender;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.position,
    required this.department,
    required this.joiningDate,
    required this.avatarUrl,
    this.salaryInfo,
    this.dob,
    this.gender,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      position: json['position'] ?? '',
      department: json['department'] ?? '',
      joiningDate: json['joining_date'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      salaryInfo: json['salary_info'],
      dob: json['dob'],
      gender: json['gender'],
    );
  }
}
