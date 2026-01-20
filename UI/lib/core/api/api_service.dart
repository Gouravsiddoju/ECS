import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import 'mock_interceptor.dart';

class ApiService {
  final Dio _dio;
  final AppConfig config;

  ApiService(this.config)
      : _dio = Dio(BaseOptions(
          baseUrl: config.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    _addInterceptors();
  }

  void _addInterceptors() {
    // PREPEND MockInterceptor for demo
    _dio.interceptors.add(MockInterceptor());

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add Company ID
        options.headers['X-Company-ID'] = config.flavor == AppFlavor.royalGroup ? 'RG' : 'SP';

        // Add Language (Default to 'en', can be dynamic later)
        options.headers['Accept-Language'] = 'en';

        // TODO: Add Authorization Bearer Token
        // final token = await storage.read(key: 'jwt_token');
        // if (token != null) {
        //   options.headers['Authorization'] = 'Bearer $token';
        // }

        return handler.next(options);
      },
      onError: (DioException e, handler) {
        // Handle global errors (401, 500)
        return handler.next(e);
      },
    ));
  }

  // Auth
  Future<Response> login(Map<String, dynamic> data) => _dio.post('/api/auth/login', data: data);
  Future<Response> verifyOtp(Map<String, dynamic> data) => _dio.post('/api/auth/verify-otp', data: data);

  // Profile
  Future<Response> getProfile() => _dio.get('/api/employee/profile');

  // Leave
  Future<Response> getLeaveBalance() => _dio.get('/api/leaves/balance');
  Future<Response> getLeaveHistory() => _dio.get('/api/leaves/history');
  Future<Response> submitLeave(Map<String, dynamic> data) => _dio.post('/api/leaves/submit', data: data);

  // Payroll
  Future<Response> getPayslip(String period) => _dio.get('/api/payroll/payslip/$period');
  
  // Expenses
  Future<Response> submitExpense(FormData data) => _dio.post('/api/expenses/submit', data: data);
  
  // Approvals
  Future<Response> getPendingApprovals() => _dio.get('/api/approvals/pending');
  Future<Response> handleApprovalAction(Map<String, dynamic> data) => _dio.post('/api/approvals/action', data: data);
}
