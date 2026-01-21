import 'package:dio/dio.dart';
import '../../features/hr/model/payslip.dart';
import '../data/mock_database.dart';

class MockInterceptor extends Interceptor {
  final _db = MockDatabase();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('MOCK: ${options.method} ${options.path}');
    final path = options.path;

    // --- AUTH ---
    if (path.contains('/auth/login')) {
      final data = options.data as Map<String, dynamic>;
      final username = data['username'];
      final password = data['password'];
      
      final result = _db.login(username, password);
      
      if (result != null) {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: result
        ));
      } else {
         return handler.reject(DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: 401, data: {'message': 'Invalid credentials'}),
          type: DioExceptionType.badResponse
        ));
      }
    }

    if (path.contains('/auth/verify-otp')) {
      return handler.resolve(Response(
         requestOptions: options,
         statusCode: 200,
         data: {'status': 'success', 'message': 'Verified'}
      ));
    }

    // --- PROFILE ---
    if (path.contains('/employee/profile')) {
      final profile = _db.getProfile();
      if (profile != null) {
        // Convert model back to JSON for the API response
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': profile.id,
            'name': profile.name,
            'email': profile.email,
            'position': profile.position,
            'department': profile.department,
            'joining_date': profile.joiningDate,
            'avatar_url': profile.avatarUrl,
            'dob': profile.dob,
            'gender': profile.gender,
            'salary_info': profile.salaryInfo
          }
        ));
      } else {
        // Unauthorized if no user logged in
         return handler.reject(DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: 401),
        ));
      }
    }

    if (path.contains('/employee/update')) {
      final data = options.data as Map<String, dynamic>;
      _db.updateProfile(data);
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'message': 'Profile updated successfully'}
      ));
    }

    // --- LEAVES ---
    if (path.contains('/leaves/balance')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'balances': _db.getLeaveBalance()}
      ));
    }
    
    if (path.contains('/leaves/history')) {
       return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'history': _db.getLeaveHistory()}
      ));
    }

    if (path.contains('/leaves/submit')) {
      _db.submitLeave(options.data ?? {});
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          "status": "success",
          "message": "Leave request submitted for approval."
        }
      ));
    }
    
    // --- APPROVALS ---
    if (path.contains('/approvals/pending')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'requests': _db.getPendingApprovals()}
      ));
    }

    if (path.contains('/approvals/action')) {
      final data = options.data as Map<String, dynamic>;
      final id = data['id'];
      final action = data['action'];
      
      _db.handleApprovalAction(id, action, 'Leave'); // Defaulting type or verify if needed
      
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'message': 'Request processed'}
      ));
    }

    // --- PAYROLL ---
    if (path.contains('/payroll/history')) {
      // Need to serialize list of Payslip objects to JSON
      final payslips = _db.getPayslips().map((p) => {
        'id': p.id,
        'month': p.month,
        'netPay': p.netPay,
        'status': p.status,
        'download_url': p.downloadUrl
      }).toList();

      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'payslips': payslips}
      ));
    }
    
    // --- HR LETTERS (Still Static/Semi-dynamic for now) ---
    if (path.contains('/hr-letters/types')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'types': [
            {'id': 'SC', 'name': 'Salary Certificate'},
            {'id': 'NOC', 'name': 'NOC Letter'},
            {'id': 'EMP_CERT', 'name': 'Employment Certificate'},
            {'id': 'BANK_RYL', 'name': 'Bank Letter (Royal Bank)'},
          ]
        }
      ));
    }

    if (path.contains('/hr-letters/request')) {
       return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'message': 'Letter request submitted'}
      ));
    }

    if (path.contains('/hr-letters/history')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'requests': [
            {'id': 'LTR_001', 'type': 'Salary Certificate', 'date': '2025-08-15', 'status': 'Ready'},
          ]
        }
      ));
    }

    // --- EXPENSES ---
    if (path.contains('/expenses/submit')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'message': 'Expense submitted'}
      ));
    }

    return handler.next(options);
  }
}
