import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/finance_viewmodel.dart';
import '../model/approval_item.dart';
import '../../../core/theme/app_theme.dart';

class ApprovalInboxView extends StatelessWidget {
  const ApprovalInboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pending Approval'),
          bottom: const TabBar(
            labelColor: AppTheme.royalBlue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppTheme.royalBlue,
            tabs: [
              Tab(text: 'Finance'),
              Tab(text: 'Procurement'),
              Tab(text: 'HR'),
            ],
          ),
        ),
        body: Consumer<FinanceViewModel>(
          builder: (context, viewModel, _) {
            return TabBarView(
              children: [
                _buildList(context, viewModel.financeItems),
                _buildList(context, viewModel.procurementItems),
                _buildList(context, viewModel.hrItems),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<ApprovalItem> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No pending approvals'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    Text(
                      '${item.date} >',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.subtitle, style: const TextStyle(color: Colors.grey)),
                    if (item.amount > 0)
                      Text(
                        '${item.amount.toStringAsFixed(0)} AED',
                        style: const TextStyle(
                          color: AppTheme.royalBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      // Navigate to logic based on type. For demo, we assume finance detail
                      if (item.type == ApprovalType.finance || item.type == ApprovalType.procurement) {
                         context.push('/approval/detail', extra: item);
                      }
                    },
                    child: const Text('View Details'),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
