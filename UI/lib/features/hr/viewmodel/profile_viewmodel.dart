import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../shared/models/employee.dart';

class ProfileViewModel extends ChangeNotifier {
  final ApiService _apiService;
  
  Employee? _employee;
  bool _isLoading = false;
  String? _errorMessage;

  ProfileViewModel(this._apiService);

  Employee? get employee => _employee;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProfile() async {
    _isLoading = true;
     _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getProfile();
      if (response.statusCode == 200) {
        _employee = Employee.fromJson(response.data);
      } else {
        _errorMessage = 'Failed to load profile';
      }
    } catch (e) {
      _errorMessage = 'Failed to load profile: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
