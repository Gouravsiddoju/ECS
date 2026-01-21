import 'package:flutter/foundation.dart';
import '../../../../core/api/api_service.dart';
import 'user_model.dart';

enum AuthState { initial, loading, mfaRequired, authenticated, error }

class AuthViewModel extends ChangeNotifier {
  final ApiService _apiService;

  AuthViewModel(this._apiService);

  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  // Login
  Future<void> login(String username, String password) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Call API (Intercepted by MockInterceptor -> MockDatabase)
      final response = await _apiService.login({
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          // Creating user from response
          final userData = data['user'];
          _currentUser = User(
            id: userData['id'],
            email: userData['email'],
            name: userData['name'],
            token: data['token'],
            roles: [userData['role'].toString().toUpperCase()],
          );

          // For this specific mock flow, skipping MFA or handling it if needed.
          // The mock DB returns success immediately for login. 
          // If we want MFA, we'd need the API to return "mfa_required".
          // For now, let's go straight to authenticated for smooth demo.
          _state = AuthState.authenticated;
        } else {
          _state = AuthState.error;
          _errorMessage = data['message'] ?? 'Login failed';
        }
      } else {
        _state = AuthState.error;
        _errorMessage = 'Login failed';
      }
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'Invalid credentials or network error';
      print(e);
    }
    notifyListeners();
  }

  // Verify OTP (Keeping basic for now structure if we re-enable MFA)
  Future<void> verifyOtp(String otp) async {
     // ... logic if needed later
  }

  void logout() {
    _currentUser = null;
    _state = AuthState.initial;
    notifyListeners();
  }
}
