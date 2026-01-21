import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart'; // Fixed import path
import '../model/hr_letter.dart';

class HRLetterViewModel extends ChangeNotifier {
  final ApiService _apiService;

  HRLetterViewModel(this._apiService);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<HRLetterType> _types = [];
  List<HRLetterType> get types => _types;

  List<HRLetterRequest> _history = [];
  List<HRLetterRequest> get history => _history;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchLetterTypes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getHRLetterTypes();
      final List data = response.data['types'];
      _types = data.map((e) => HRLetterType.fromJson(e)).toList();
    } catch (e) {
      _errorMessage = 'Failed to load letter types';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.getHRLetterHistory();
      final List data = response.data['requests'];
      _history = data.map((e) => HRLetterRequest.fromJson(e)).toList();
    } catch (e) {
      _errorMessage = 'Failed to load history';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitRequest(String typeId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.submitHRLetterRequest({'type_id': typeId});
      await fetchHistory(); // Refresh history
      return true;
    } catch (e) {
      _errorMessage = 'Failed to submit request';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
