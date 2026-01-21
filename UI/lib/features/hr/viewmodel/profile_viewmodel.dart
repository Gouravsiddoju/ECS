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

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.updateProfile(data);
      if (response.statusCode == 200) {
        // Optimistic update
        if (_employee != null) {
          _employee = Employee(
            id: _employee!.id,
            name: _employee!.name,
            email: data['email'] ?? _employee!.email,
            position: _employee!.position,
            department: _employee!.department,
            joiningDate: _employee!.joiningDate,
            avatarUrl: _employee!.avatarUrl,
            salaryInfo: _employee!.salaryInfo,
          );
        }
        return true;
      } else {
        _errorMessage = 'Failed to update profile';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
