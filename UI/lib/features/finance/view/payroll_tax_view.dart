import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PayrollTaxView extends StatelessWidget {
  const PayrollTaxView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payroll & Tax'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance),
            title: const Text('Bank Information'),
            subtitle: const Text('***5678 - NBE'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDialog(context, 'Bank Information', 'National Bank of Egypt\nAccount: 1234-5678-9012\nIBAN: EG1234567890'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.percent),
            title: const Text('Tax Code'),
            subtitle: const Text('EG-TX-998877'),
            onTap: () => _showDialog(context, 'Tax Details', 'Tax Code: EG-TX-998877\nTax Bracket: 15%\nExemptions: None'),
          ),
          const Divider(),
           ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Social Insurance'),
            subtitle: const Text('Active - Level A'),
            onTap: () => _showDialog(context, 'Social Insurance', 'Status: Active\nNumber: 99887766\nContribution: 11%'),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Close'))
        ],
      ),
    );
  }
}
