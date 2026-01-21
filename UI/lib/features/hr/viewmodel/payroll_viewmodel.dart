import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../model/payslip.dart';

class PayrollViewModel extends ChangeNotifier {
  final ApiService? apiService;

  List<Payslip> _payslips = [];
  bool _isLoading = false;
  String? _errorMessage;

  PayrollViewModel({this.apiService});

  List<Payslip> get payslips => _payslips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPayslips() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (apiService != null) {
        final response = await apiService!.getPayslips();
        if (response.statusCode == 200) {
          final List<dynamic> list = response.data['payslips'];
          _payslips = list.map((e) => Payslip.fromJson(e)).toList();
        } else {
          _errorMessage = 'Failed to load payslips';
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to load payslips: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
