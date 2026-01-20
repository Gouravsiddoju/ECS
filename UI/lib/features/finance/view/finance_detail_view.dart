import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../model/approval_item.dart';
import '../viewmodel/finance_viewmodel.dart';
import '../../../core/widgets/common_widgets.dart';

class FinanceDetailView extends StatelessWidget {
  final ApprovalItem item;

  const FinanceDetailView({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lines Detail')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Item Description'),
                  const SizedBox(height: 10),
                  ...item.lineItems.map((line) => _buildLineItem(line)),
                  
                  const SizedBox(height: 20),
                  _buildSummaryRow('Total Amount', '${item.totalAmount} AED', isBold: true),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      context.read<FinanceViewModel>().rejectItem(item.id);
                      context.pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<FinanceViewModel>().approveItem(item.id);
                      context.pop();
                    },
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const Icon(Icons.print_outlined, color: Colors.grey),
      ],
    );
  }

  Widget _buildLineItem(LineItem line) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
           _buildRow('Item Description', line.description),
           const Divider(),
           _buildRow('Quantity', line.quantity.toString()),
           const Divider(),
           _buildRow('Unit Price', '${line.unitPrice} AED'),
           const Divider(),
           _buildRow('Total Line Amount', '${line.total} AED'),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
     return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(
          color: isBold ? Colors.black : Colors.grey, 
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal
        )),
        Text(value, style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          fontSize: isBold ? 18 : 14
        )),
      ],
    );
  }
}
