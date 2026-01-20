import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../model/leave_request.dart';

class LeaveViewModel extends ChangeNotifier {
  final ApiService? apiService; // Optional for now until DI is perfect

  List<LeaveRequest> _requests = [];
  List<LeaveBalance> _balances = [];
  bool _isLoading = false;
  String? _errorMessage;

  LeaveViewModel({this.apiService});

  List<LeaveRequest> get requests => _requests;
  List<LeaveBalance> get balances => _balances;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch Balances
      if (apiService != null) {
        final balanceRes = await apiService!.getLeaveBalance();
        final historyRes = await apiService!.getLeaveHistory();

        if (balanceRes.statusCode == 200) {
           final List<dynamic> list = balanceRes.data['balances'];
           _balances = list.map((e) => LeaveBalance(
             type: e['type'], 
             balance: e['balance'], 
             booked: e['booked']
           )).toList();
        }

        if (historyRes.statusCode == 200) {
          final List<dynamic> list = historyRes.data['history'];
          _requests = list.map((e) => LeaveRequest.fromJson(e)).toList();
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to load leave data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitLeave(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      if (apiService != null) {
        final response = await apiService!.submitLeave(data);
        if (response.statusCode == 200) {
           // Optimistic Update or Refresh
           _requests.insert(0, LeaveRequest(
            id: response.data['transaction_id'],
            leaveType: data['leave_type_id'] ?? 'Leave',
            startDate: data['start_date'],
            endDate: data['end_date'],
            status: 'Pending',
            days: 0, // Calculate if needed
          ));
          return true;
        }
      }
      return false;
    } catch (e) {
      _errorMessage = 'Submission failed';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
