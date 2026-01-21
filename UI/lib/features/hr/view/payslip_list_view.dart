import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/payroll_viewmodel.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/config/app_config.dart';
import '../model/payslip.dart';

class PayslipListView extends StatelessWidget {
  const PayslipListView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => PayrollViewModel(apiService: ApiService(config!))..fetchPayslips(),
      child: const _PayslipListViewContent(),
    );
  }
}

class _PayslipListViewContent extends StatelessWidget {
  const _PayslipListViewContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<PayrollViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Payslips', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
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
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : viewModel.payslips.isEmpty
              ? Center(child: Text('No payslips found', style: TextStyle(color: Colors.grey.shade500)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: viewModel.payslips.length,
                  itemBuilder: (context, index) {
                    final payslip = viewModel.payslips[index];
                    return _buildPayslipCard(context, payslip, theme);
                  },
                ),
    );
  }

  Widget _buildPayslipCard(BuildContext context, Payslip payslip, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
        ),
        title: Text(
          payslip.month,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Text(
              'Net Pay: ${payslip.netPay}',
              style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                payslip.status,
                style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.download_outlined, size: 20),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Downloading ${payslip.month} payslip...')),
                );
              },
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        onTap: () {
          context.push('/payslip/detail', extra: payslip); 
        },
      ),
    );
  }
}
