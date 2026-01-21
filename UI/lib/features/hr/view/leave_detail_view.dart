import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../model/leave_request.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../approval/viewmodel/approval_viewmodel.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/config/app_config.dart';

class LeaveDetailView extends StatelessWidget {
  final LeaveRequest? leave;

  const LeaveDetailView({super.key, this.leave});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthViewModel>().currentUser;
    final isManager = user?.isManager ?? false;

    // Fallback if no leave payload (shouldn't happen in normal flow)
    if (leave == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail')),
        body: const Center(child: Text('No leave details found')),
      );
    }

    // Wrap in ProxyProvider or similar if possible, but for now accessing ApprovalViewModel via Provider is cleanest if it's up the tree.
    // However, ApprovalViewModel is scoped to ApprovalInboxView usually. We should probably provide it or use a service.
    // For simplicity, let's assume we can create/access an instance or better yet, use ApiService directly if simple, 
    // BUT maintaining ViewModel pattern is better. Let's wrap body in ChangeNotifierProvider for a fresh ApprovalViewModel 
    // OR ideally we should have a shared Approval/LeaveAction ViewModel.
    
    // Let's use a fresh ApprovalViewModel for this view since it needs to perform actions.
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => ApprovalViewModel(apiService: ApiService(config!)),
      child: Builder(
        builder: (context) {
           // We need to capture the context under the provider to use read<ApprovalViewModel>
           return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Leave Detail', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              onPressed: () => context.pop(),
            ),
          ),
        ),
      ),
      body: Consumer<ApprovalViewModel>(
        builder: (context, viewModel, child) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue.shade100),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Row(
                            children: const [
                              Text('Print', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              SizedBox(width: 4),
                              Icon(Icons.print, size: 16, color: Colors.grey),
                            ],
                          )
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    
                    // Table Rows
                    _buildTableRow('Transaction ID', leave!.id?.toString() ?? 'N/A'),
                    _buildTableRow('Absence Type', leave!.leaveType),
                    _buildTableRow('Start Date', leave!.startDate),
                    _buildTableRow('End Date', leave!.endDate),
                    _buildTableRow('Days', '${leave!.days}'),
                    _buildTableRow('Status', leave!.status, 
                      color: leave!.status == 'Approved' ? Colors.green : (leave!.status == 'Rejected' ? Colors.red : Colors.orange)
                    ),
                    _buildTableRow('Remarks', 'Leave Request', isLast: true),
                  ],
                ),
              ),
            ),
          ),
          
          // Action Buttons - ONLY FOR MANAGERS and NOT for their own requests
          if (isManager && leave!.status == 'Pending') // Only show actions if Pending
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: viewModel.isLoading ? null : () async {
                         if (leave?.id != null) {
                           await viewModel.rejectRequest(leave!.id!);
                           if (context.mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave Rejected')));
                             context.pop();
                           }
                         }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: viewModel.isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                          : const Text('Reject', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: viewModel.isLoading ? null : () async {
                         if (leave?.id != null) {
                           await viewModel.approveRequest(leave!.id!);
                            if (context.mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave Approved')));
                             context.pop();
                           }
                         }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: viewModel.isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      ),
    ); // Scaffold
        } // Builder
      ),
    ); // ChangeNotifierProvider
  }

  Widget _buildTableRow(String label, String value, {bool isLast = false, Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87))),
          Expanded(flex: 3, child: Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color ?? Colors.black), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
