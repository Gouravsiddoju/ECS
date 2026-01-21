import '../../shared/models/employee.dart';
import '../../features/hr/model/payslip.dart';

class MockDatabase {
  // Singleton
  static final MockDatabase _instance = MockDatabase._internal();
  factory MockDatabase() => _instance;
  MockDatabase._internal() {
    _initializeData();
  }

  // State
  String? currentUserId;
  
  // Data Stores
  final Map<String, Employee> _users = {};
  final Map<String, String> _passwords = {}; // username -> userId mapping for login
  final Map<String, List<Map<String, dynamic>>> _leaveBalances = {}; // userId -> list of balances
  final Map<String, List<Map<String, dynamic>>> _leaveHistory = {}; // userId -> list of history items
  final Map<String, List<Payslip>> _payslips = {}; // userId -> list of payslips
  final Map<String, List<Map<String, dynamic>>> _approvalRequests = {}; // userId (manager) -> list of requests to approve

  void _initializeData() {
    // 1. Ahmed (Standard Employee)
    _createUser(
      id: 'EMP001',
      username: 'ahmed',
      name: 'Ahmed Al-Farsi',
      email: 'ahmed.alfarsi@royalgroup.com',
      position: 'Software Engineer',
      department: 'IT',
      joiningDate: '15-Mar-2022',
      imgId: '11',
      dob: '12-Jan-1995',
      gender: 'Male',
      salary: 12000,
    );
     _addLeaveData('EMP001', annual: 18, sick: 10);
     _addPayslips('EMP001', baseNet: 12000);

    // 2. Sarah (Manager)
    _createUser(
      id: 'MGR001',
      username: 'sarah',
      name: 'Sarah Connor',
      email: 'sarah.connor@royalgroup.com',
      position: 'Engineering Manager',
      department: 'IT',
      joiningDate: '10-Jun-2019',
      imgId: '5',
      dob: '22-Aug-1988',
      gender: 'Female',
      salary: 25000,
    );
    _addLeaveData('MGR001', annual: 25, sick: 12);
    _addPayslips('MGR001', baseNet: 25000);
    _addApprovalRequests('MGR001');

    // 3. Fatima (HR)
    _createUser(
      id: 'HR001',
      username: 'fatima',
      name: 'Fatima Khalid',
      email: 'fatima.khalid@royalgroup.com',
      position: 'HR Specialist',
      department: 'Human Resources',
      joiningDate: '01-Feb-2021',
      imgId: '9',
      dob: '05-May-1992',
      gender: 'Female',
      salary: 15000,
    );
    _addLeaveData('HR001', annual: 22, sick: 10);
    _addPayslips('HR001', baseNet: 15000);
    _addApprovalRequests('HR001'); // HR also gets approvals

    // 4. John (Finance)
    _createUser(
      id: 'FIN001',
      username: 'john',
      name: 'John Smith',
      email: 'john.smith@royalgroup.com',
      position: 'Senior Accountant',
      department: 'Finance',
      joiningDate: '20-Nov-2020',
      imgId: '3',
      dob: '30-Sep-1990',
      gender: 'Male',
      salary: 18000,
    );
    _addLeaveData('FIN001', annual: 20, sick: 10);
    _addPayslips('FIN001', baseNet: 18000);

    // Set Default User for now (or null to force login)
    // currentUserId = 'EMP001'; 
  }

  void _createUser({
    required String id,
    required String username,
    required String name,
    required String email,
    required String position,
    required String department,
    required String joiningDate,
    required String imgId,
    required String dob,
    required String gender,
    required double salary,
  }) {
    _users[id] = Employee(
      id: id,
      name: name,
      email: email,
      position: position,
      department: department,
      joiningDate: joiningDate,
      avatarUrl: 'https://i.pravatar.cc/300?img=$imgId',
      dob: dob,
      gender: gender,
      salaryInfo: {
        'basic': salary * 0.6,
        'housing': salary * 0.3,
        'transport': salary * 0.1,
        'currency': 'AED',
        'total': salary,
      },
    );
    _passwords[username] = id; 
    _passwords[email] = id; // Allow login by email too
  }

  void _addLeaveData(String userId, {required int annual, required int sick}) {
    _leaveBalances[userId] = [
      {'type': 'Annual Leave', 'balance': annual, 'booked': 0},
      {'type': 'Sick Leave', 'balance': sick, 'booked': 0},
      {'type': 'Unpaid Leave', 'balance': 0, 'booked': 0},
    ];

    _leaveHistory[userId] = [
      {
        'transaction_id': 'TRX_${userId}_01',
        'leave_type_id': 'Annual Leave',
        'start_date': '10-Jan-2026',
        'end_date': '12-Jan-2026',
        'status': 'Approved',
        'duration': 3
      },
    ];
  }

  void _addPayslips(String userId, {required double baseNet}) {
    _payslips[userId] = [
      Payslip(id: 'PAY_JAN_26', month: 'January 2026', netPay: '$baseNet AED', status: 'Paid', downloadUrl: ''),
      Payslip(id: 'PAY_DEC_25', month: 'December 2025', netPay: '$baseNet AED', status: 'Paid', downloadUrl: ''),
      Payslip(id: 'PAY_NOV_25', month: 'November 2025', netPay: '${baseNet - 200} AED', status: 'Paid', downloadUrl: ''),
      Payslip(id: 'PAY_OCT_25', month: 'October 2025', netPay: '$baseNet AED', status: 'Paid', downloadUrl: ''),
      Payslip(id: 'PAY_SEP_25', month: 'September 2025', netPay: '$baseNet AED', status: 'Paid', downloadUrl: ''),
    ];
  }

  void _addApprovalRequests(String userId) {
    _approvalRequests[userId] = [
      {
        'transaction_id': 'REQ_001',
        'requester_name': 'Ahmed Al-Farsi',
        'transaction_type': 'Leave Request',
        'request_date': '2026-01-20',
        'details': 'Annual Leave (2 Days)',
        'status': 'Pending'
      },
      {
         'transaction_id': 'REQ_002',
         'requester_name': 'John Smith',
         'transaction_type': 'Expense Claim',
         'request_date': '2026-01-19',
         'details': 'Client Lunch (350 AED)',
         'status': 'Pending'
      }
    ];
  }

  // --- Public Methods ---

  Map<String, dynamic>? login(String username, String password) {
    if (password != '123456') return null;
    final userId = _passwords[username];
    if (userId == null) return null;
    
    currentUserId = userId;
    final user = _users[userId]!;
    
    return {
      'status': 'success',
      'token': 'mock_token_$userId',
      'user': {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'role': user.position.contains('Manager') ? 'Manager' : (user.position.contains('HR') ? 'HR' : 'Employee'),
      }
    };
  }

  Employee? getProfile() {
    if (currentUserId == null) return null;
    return _users[currentUserId];
  }

  void updateProfile(Map<String, dynamic> data) {
    if (currentUserId == null) return;
    final oldUser = _users[currentUserId]!;
    
    // Create new user with updated fields
    _users[currentUserId!] = Employee(
      id: oldUser.id,
      name: data['name'] ?? oldUser.name,
      email: data['email'] ?? oldUser.email,
      position: oldUser.position, // Not editable
      department: oldUser.department, // Not editable
      joiningDate: oldUser.joiningDate,
      avatarUrl: oldUser.avatarUrl,
      dob: data['dob'] ?? oldUser.dob,
      gender: data['gender'] ?? oldUser.gender,
      salaryInfo: oldUser.salaryInfo,
    );
  }

  List<Map<String, dynamic>> getLeaveBalance() => _leaveBalances[currentUserId] ?? [];
  List<Map<String, dynamic>> getLeaveHistory() => _leaveHistory[currentUserId] ?? [];
  
  void submitLeave(Map<String, dynamic> data) {
    if (currentUserId == null) return;
    
    final leaveId = 'TRX_${DateTime.now().millisecondsSinceEpoch}';
    final request = {
      'transaction_id': leaveId,
      'leave_type_id': data['leave_type_id'] ?? 'Annual Leave',
      'start_date': data['start_date'],
      'end_date': data['end_date'],
      'status': 'Pending',
      'duration': 5 // Mock duration
    };
    
    // 1. Add to Employee History
    if (_leaveHistory[currentUserId] == null) _leaveHistory[currentUserId!] = [];
    _leaveHistory[currentUserId]!.insert(0, request);
    
    // 2. Add to Manager's Approval Queue (Hardcoded to Sarah for demo)
    // Only if the current user is NOT Sarah (Managers auto-approve? or go to HR? Simplification: go to Sarah)
    if (currentUserId != 'MGR001') {
      final managerId = 'MGR001'; 
      if (_approvalRequests[managerId] == null) _approvalRequests[managerId] = [];
      
      _approvalRequests[managerId]!.add({
        'transaction_id': leaveId,
        'requester_name': _users[currentUserId]?.name ?? 'Employee',
        'transaction_type': 'Leave Request',
        'request_date': DateTime.now().toString().split(' ')[0],
        'details': '${request['leave_type_id']} (${request['duration']} Days)',
        'status': 'Pending',
        'requester_id': currentUserId, // Store who requested it
        'start_date': request['start_date'],
        'end_date': request['end_date'],
        'leave_type_id': request['leave_type_id'],
        'duration': request['duration'],
      });
    }
  }

  void handleApprovalAction(String id, String action, String type) {
    if (currentUserId == null) return;
    
    // 1. Update Manager's Queue
    final requests = _approvalRequests[currentUserId];
    if (requests != null) {
      final index = requests.indexWhere((r) => r['transaction_id'] == id);
      if (index != -1) {
        requests[index]['status'] = action == 'APPROVE' ? 'Approved' : 'Rejected';
        
        // 2. Update Employee's History
        final requesterId = requests[index]['requester_id'];
        if (requesterId != null) {
           final empHistory = _leaveHistory[requesterId];
           if (empHistory != null) {
             final empIndex = empHistory.indexWhere((r) => r['transaction_id'] == id);
             if (empIndex != -1) {
               empHistory[empIndex]['status'] = action == 'APPROVE' ? 'Approved' : 'Rejected';
             }
           }
        }
      }
    }
  }

  List<Payslip> getPayslips() => _payslips[currentUserId] ?? [];

  List<Map<String, dynamic>> getPendingApprovals() {
     if (currentUserId == null) return [];
     final list = _approvalRequests[currentUserId] ?? [];
     return list.where((r) => r['status'] == 'Pending').toList();
  }
}
