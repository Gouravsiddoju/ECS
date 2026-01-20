import 'package:dio/dio.dart';
import 'dart:convert';

class MockInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Pass through to onResponse immediately with mock data
    // In a real mock server, we would check options.path
    
    final path = options.path;
    
    if (path.contains('/auth/login')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'token': 'mock_jwt_token', 'user': {'id': '10234', 'name': 'Sameer Kottila'}}
      ));
    }

    if (path.contains('/auth/verify-otp')) {
      return handler.resolve(Response(
         requestOptions: options,
         statusCode: 200,
         data: {'status': 'success', 'message': 'Verified'}
      ));
    }

    if (path.contains('/employee/profile')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'id': '10234',
          'name': 'Sameer Kottila',
          'email': 'demo@royalgroup.com',
          'position': 'Junior Full Stack Developer',
          'department': 'Information Technology',
          'joining_date': '14-Nov-1999',
          'avatar_url': 'https://i.pravatar.cc/300'
        }
      ));
    }

    if (path.contains('/leaves/balance')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'balances': [
            {'type': 'Annual Leave', 'balance': 20, 'booked': 0},
            {'type': 'Sick Leave', 'balance': 11, 'booked': 0},
            {'type': 'Unpaid Leave', 'balance': 0, 'booked': 0},
          ]
        }
      ));
    }
    
    if (path.contains('/leaves/history')) {
       return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'history': [
            {
              'transaction_id': 'TRX_001',
              'leave_type_id': 'Annual Leave',
              'start_date': '20-Sept-2025',
              'end_date': '22-Sept-2025',
              'status': 'Approved',
              'duration': 2
            },
            {
              'transaction_id': 'TRX_002',
              'leave_type_id': 'Sick Leave',
              'start_date': '10-Aug-2025',
              'end_date': '11-Aug-2025',
              'status': 'Rejected',
              'duration': 1
            }
          ]
        }
      ));
    }

    if (path.contains('/leaves/submit')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          "status": "success",
          "transaction_id": "TRX_${DateTime.now().millisecondsSinceEpoch}",
          "message": "Leave request submitted for approval."
        }
      ));
    }
    
    if (path.contains('/approvals/pending')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {
          'requests': [
            {
              'transaction_id': 'REQ_001',
              'requester_name': 'Ahmed Al-Farsi',
              'transaction_type': 'Leave Request',
              'request_date': '2025-09-21',
              'details': 'Annual Leave (5 Days)',
              'status': 'Pending'
            },
             {
              'transaction_id': 'REQ_002',
              'requester_name': 'Sarah John',
              'transaction_type': 'Expense Claim',
              'request_date': '2025-09-20',
              'details': 'Client Dinner (500 AED)',
              'status': 'Pending'
            }
          ]
        }
      ));
    }
    
    if (path.contains('/expenses/submit')) {
      return handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success', 'message': 'Expense submitted'}
      ));
    }

    // Default fallthrough
    return handler.next(options);
  }
}
