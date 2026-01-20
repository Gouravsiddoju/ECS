import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../model/approval_request.dart';

class ApprovalViewModel extends ChangeNotifier {
  final ApiService? apiService;

  List<ApprovalRequest> _pendingRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  ApprovalViewModel({this.apiService});

  List<ApprovalRequest> get pendingRequests => _pendingRequests;
  bool get isLoading => _isLoading;

  Future<void> fetchPendingApprovals() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (apiService != null) {
        final response = await apiService!.getPendingApprovals();
        if (response.statusCode == 200) {
           final List<dynamic> list = response.data['requests'];
           _pendingRequests = list.map((e) => ApprovalRequest.fromJson(e)).toList();
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to load approvals';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> approveRequest(String id) async {
    await _handleAction(id, 'APPROVE');
  }

  Future<void> rejectRequest(String id) async {
    await _handleAction(id, 'REJECT');
  }

  Future<void> _handleAction(String id, String action) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (apiService != null) {
        await apiService!.handleApprovalAction({'id': id, 'action': action});
        _pendingRequests.removeWhere((r) => r.id == id);
      }
    } catch (e) {
       _errorMessage = 'Action failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
