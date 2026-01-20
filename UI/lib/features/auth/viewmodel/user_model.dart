class User {
  final String id;
  final String email;
  final String name;
  final String token;

  final List<String> roles;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.token,
    this.roles = const [],
  });

  bool get isManager => roles.contains('MANAGER') || roles.contains('HR_MANAGER');
  bool get isFinance => roles.contains('FINANCE_MANAGER');
  bool get isHr => roles.contains('HR_MANAGER');
}
