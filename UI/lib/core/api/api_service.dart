import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../constants/api_constants.dart';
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
  Future<Response> login(Map<String, dynamic> data) => _dio.post(ApiConstants.authLogin, data: data);
  Future<Response> verifyOtp(Map<String, dynamic> data) => _dio.post(ApiConstants.authVerifyOtp, data: data);

  // Profile
  Future<Response> getProfile() => _dio.get(ApiConstants.employeeProfile);
  Future<Response> updateProfile(Map<String, dynamic> data) => _dio.post(ApiConstants.employeeProfileUpdate, data: data);

  // Leave
  Future<Response> getLeaveBalance() => _dio.get(ApiConstants.leavesBalance);
  Future<Response> getLeaveHistory() => _dio.get(ApiConstants.leavesHistory);
  Future<Response> submitLeave(Map<String, dynamic> data) => _dio.post(ApiConstants.leavesSubmit, data: data);

  // Payroll
  Future<Response> getPayslip(String period) => _dio.get(ApiConstants.payslip(period));
  
  // Expenses
  Future<Response> submitExpense(FormData data) => _dio.post(ApiConstants.expensesSubmit, data: data);
  
  // Approvals
  Future<Response> getPendingApprovals() => _dio.get(ApiConstants.approvalsPending);
  Future<Response> handleApprovalAction(Map<String, dynamic> data) => _dio.post(ApiConstants.approvalsAction, data: data);

  // HR Letters
  Future<Response> getHRLetterTypes() => _dio.get(ApiConstants.hrLettersTypes);
  Future<Response> submitHRLetterRequest(Map<String, dynamic> data) => _dio.post(ApiConstants.hrLettersRequest, data: data);  
  Future<Response> getHRLetterHistory() async {
    return await _dio.get(ApiConstants.hrLettersHistory);
  }

  Future<Response> getPayslips() async {
    return await _dio.get(ApiConstants.payslipHistory);
  }
}
