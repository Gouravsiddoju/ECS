import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PayslipView extends StatelessWidget {
  const PayslipView({super.key});

  @override
  Widget build(BuildContext context) {
    // Mocking a loaded PDF state
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payslip - Sept 2025'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Downloading Payslip...')),
              );
            },
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Payslip PDF Viewer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
             const SizedBox(height: 8),
            const Text(
              'Mock Display of Sept_2025_Payslip.pdf',
              style: TextStyle(color: Colors.grey),
            ),
             const SizedBox(height: 24),
             // Mock PDF Page
             Container(
               width: 300,
               height: 400,
               decoration: BoxDecoration(
                 border: Border.all(color: Colors.grey),
                 color: Colors.white,
               ),
               child: const Center(child: Text('[PDF Content Placeholder]')),
             )
          ],
        ),
      ),
    );
  }
}
