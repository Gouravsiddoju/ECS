import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_service.dart';

class FinanceViewModel extends ChangeNotifier {
  final ApiService? apiService;
  
  bool _isLoading = false;
  String? _errorMessage;

  FinanceViewModel({this.apiService});

  bool get isLoading => _isLoading;

  Future<bool> submitExpense({
    required String amount,
    required String date,
    required String type,
    required XFile? receipt,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create FormData
      FormData formData = FormData.fromMap({
        'amount': amount,
        'expense_date': date,
        'category': type,
        if (receipt != null)
          'receipt': await MultipartFile.fromFile(receipt.path, filename: 'receipt.jpg'),
      });

      if (apiService != null) {
        final response = await apiService!.submitExpense(formData);
        return response.statusCode == 200;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to submit expense';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
