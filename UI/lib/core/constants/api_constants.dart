class ApiConstants {
  static const String authLogin = '/api/auth/login';
  static const String authVerifyOtp = '/api/auth/verify-otp';
  static const String employeeProfile = '/api/employee/profile';
  static const String leavesHistory = '/api/leaves/history';
  static const String leavesSubmit = '/api/leaves/submit';
  static const String leavesBalance = '/api/leaves/balance';
  static const String expensesSubmit = '/api/expenses/submit';
  static const String approvalsPending = '/api/approvals/pending';
  static const String approvalsAction = '/api/approvals/action';
  
  // Helper for dynamic paths
  static String payslip(String period) => '/api/payroll/payslip/$period';
}
