import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'user_model.dart';

enum AuthState { initial, loading, mfaRequired, authenticated, error }

class AuthViewModel extends ChangeNotifier {
  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  String? _pendingEmail;

  // Simulate Login
  Future<void> login(String email, String password) async {
    _state = AuthState.loading;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Mock API delay

    // Accept any valid email format for demo purposes, or specific test accounts
    if (password == 'password') {
      _pendingEmail = email; // Store email to determine role later
      
      // Simulate MFA Challenge needed for first time
      _state = AuthState.mfaRequired;
      notifyListeners();
    } else {
      _state = AuthState.error;
      _errorMessage = 'Invalid credentials';
      notifyListeners();
    }
  }

  // Verify OTP
  Future<void> verifyOtp(String otp) async {
    _state = AuthState.loading;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (otp == '1234') {
      // Determine Roles based on the email used in login
      List<String> roles = ['EMPLOYEE']; // Default
      String name = 'Employee User';

      if (_pendingEmail != null) {
        if (_pendingEmail!.contains('manager')) {
          roles = ['MANAGER', 'HR_MANAGER'];
          name = 'Manager User';
        } else if (_pendingEmail!.contains('finance')) {
          roles = ['FINANCE_MANAGER'];
          name = 'Finance User';
        } else if (_pendingEmail!.contains('hr')) {
          roles = ['HR_MANAGER'];
          name = 'HR User';
        }
      }

      _currentUser = User(
        id: '1', 
        email: _pendingEmail ?? 'demo@royalgroup.com', 
        name: name, 
        token: 'jwt_mock_token',
        roles: roles
      );
      _state = AuthState.authenticated;
      notifyListeners();
    } else {
      _state = AuthState.mfaRequired; // Go back to MFA dialog
      _errorMessage = 'Invalid OTP';
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    _state = AuthState.initial;
    notifyListeners();
  }
}
