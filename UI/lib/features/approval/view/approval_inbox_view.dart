import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/approval_viewmodel.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';

class ApprovalInboxView extends StatelessWidget {
  const ApprovalInboxView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => ApprovalViewModel(apiService: ApiService(config!)), // We'll use mock data in view for UI match
      child: const _ApprovalInboxContent(),
    );
  }
}

class _ApprovalInboxContent extends StatelessWidget {
  const _ApprovalInboxContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock Data matching the screenshot
    final requests = [
      _MockRequest('Annual Leave', '11 Days Old', 'Muhammad Nauman', '08-03-25 / 10-03-25', '2 Days'),
      _MockRequest('Sick Leave', '11 Days Old', 'Muhammad Nauman', '08-03-25 / 10-03-25', '2 Days'),
      _MockRequest('Sick Leave', '11 Days Old', 'Muhammad Nauman', '08-03-25 / 10-03-25', '2 Days'),
      _MockRequest('Sick Leave', '11 Days Old', 'Muhammad Nauman', '08-03-25 / 10-03-25', '2 Days'),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Human Resource', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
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
      body: Column(
        children: [
          // Search and Filter
          Padding(
             padding: const EdgeInsets.all(16),
             child: Row(
               children: [
                 Expanded(
                   child: Container(
                     height: 48,
                     decoration: BoxDecoration(
                       border: Border.all(color: Colors.grey.shade300),
                       borderRadius: BorderRadius.circular(12),
                     ),
                     child: const TextField(
                       decoration: InputDecoration(
                         border: InputBorder.none,
                         prefixIcon: Icon(Icons.search, color: Colors.grey),
                         hintText: 'Search',
                         hintStyle: TextStyle(color: Colors.grey),
                         contentPadding: EdgeInsets.symmetric(vertical: 12),
                       ),
                     ),
                   ),
                 ),
                 const SizedBox(width: 12),
                 Container(
                   height: 48,
                   width: 48,
                   decoration: BoxDecoration(
                     color: theme.primaryColor,
                     borderRadius: BorderRadius.circular(12),
                   ),
                   child: const Icon(Icons.filter_list, color: Colors.white),
                 ),
               ],
             ),
          ),
          
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                return _buildRequestItem(context, requests[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, _MockRequest request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(request.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(request.timeAgo, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 8),
        
        // Card
        GestureDetector(
          onTap: () => context.push('/leave/detail'), // Navigate to detail view
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade100),
              borderRadius: BorderRadius.circular(16),
              color: Colors.grey.shade50.withOpacity(0.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.name, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(request.dateRange, style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                Row(
                  children: [
                    Text(request.duration, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500, fontSize: 13)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.blue),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _MockRequest {
  final String type;
  final String timeAgo;
  final String name;
  final String dateRange;
  final String duration;

  _MockRequest(this.type, this.timeAgo, this.name, this.dateRange, this.duration);
}
