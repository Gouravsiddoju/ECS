import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/leave_viewmodel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';

class LeaveSummaryView extends StatefulWidget {
  const LeaveSummaryView({super.key});

  @override
  State<LeaveSummaryView> createState() => _LeaveSummaryViewState();
}

class _LeaveSummaryViewState extends State<LeaveSummaryView> {
  int _selectedTabIndex = 1; // Default to 'Approved' as per screenshot

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => LeaveViewModel(apiService: ApiService(config!))..fetchDashboardData(),
      child: const _LeaveSummaryViewContent(),
    );
  }
}

class _LeaveSummaryViewContent extends StatefulWidget {
  const _LeaveSummaryViewContent();

  @override
  State<_LeaveSummaryViewContent> createState() => _LeaveSummaryViewContentState();
}

class _LeaveSummaryViewContentState extends State<_LeaveSummaryViewContent> {
  int _selectedTabIndex = 0; // Default to Pending to see new requests

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<LeaveViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Blue Header Background
          Container(
            width: double.infinity,
            height: 280,
            color: theme.primaryColor,
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
             child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.pop(), 
                  child: const Icon(Icons.arrow_back, color: Colors.white)
                ),
                const SizedBox(height: 20),
                const Text('Leave Summary', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('Submit Leave', style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.only(top: 150),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total Leave Card (Balances)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         const Text('Total Leave', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                         const SizedBox(height: 4),
                         const Text('Period 1 Jan 2024 - 30 Dec 2024', style: TextStyle(fontSize: 10, color: Colors.grey)),
                         const SizedBox(height: 16),
                         
                         // Horizontal Scroll for Leave Types
                         SingleChildScrollView(
                           scrollDirection: Axis.horizontal,
                           child: Row(
                             children: viewModel.balances.isEmpty 
                              ? [const Text('Loading balances...')] 
                              : viewModel.balances.map((balance) {
                                 return Padding(
                                   padding: const EdgeInsets.only(right: 12),
                                   child: _buildBalanceCard(
                                     title: balance.type, 
                                     balance: balance.balance.toString(), 
                                     booked: balance.booked.toString(), 
                                     color: _getColorForType(balance.type, theme),
                                     icon: Icons.circle
                                   ),
                                 );
                               }).toList(),
                           ),
                         ),
                         
                         const SizedBox(height: 24),
                         
                         // Toggle Tabs
                         Container(
                           padding: const EdgeInsets.all(4),
                           decoration: BoxDecoration(
                             color: Colors.grey.shade100,
                             borderRadius: BorderRadius.circular(12),
                           ),
                           child: Row(
                             children: [
                               _buildTab('Pending', 0, theme), // Changed from Review to Pending to match API status
                               _buildTab('Approved', 1, theme),
                               _buildTab('Rejected', 2, theme),
                             ],
                           ),
                         )
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Date Header
                  Row(
                    children: [
                      Icon(Icons.history_toggle_off, color: theme.primaryColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _selectedTabIndex == 0 ? 'Pending Review' 
                          : _selectedTabIndex == 1 ? 'Approved Leaves' 
                          : 'Rejected Leaves',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Leave List Items - dynamic from ViewModel
                  if (viewModel.isLoading) 
                    const Center(child: CircularProgressIndicator())
                  else if (_getFilteredLeaves(viewModel).isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(Icons.inbox_outlined, size: 60, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No items found',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._getFilteredLeaves(viewModel).map((leave) => 
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildLeaveHistoryCardDynamic(context, theme, leave),
                      )
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          
          // Bottom Button
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: SizedBox(
               height: 56,
              child: ElevatedButton(
                onPressed: () => context.push('/leave/new').then((_) => viewModel.fetchDashboardData()), // Refresh on return
                 style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: const Text('Request Leave', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Color _getColorForType(String type, ThemeData theme) {
    if (type.contains('Sick')) return Colors.teal;
    if (type.contains('Unpaid')) return Colors.amber;
    return theme.primaryColor;
  }

  List<dynamic> _getFilteredLeaves(LeaveViewModel viewModel) {
    final statusFilter = _selectedTabIndex == 0 ? 'Pending' 
                       : _selectedTabIndex == 1 ? 'Approved' 
                       : 'Rejected';
    
    return viewModel.requests.where((r) => r.status == statusFilter).toList();
  }

  // Refactored to accept LeaveRequest object (or similar dynamic map structure from model)
  Widget _buildLeaveHistoryCardDynamic(BuildContext context, ThemeData theme, dynamic leave) {
    // Assuming leave is a LeaveRequest object based on the ViewModel
    // We need to handle this carefully. Let's assume LeaveRequest model properties
    
    final status = leave.status;
    final statusColor = status == 'Approved' ? Colors.green : status == 'Rejected' ? Colors.red : Colors.orange;
    final statusIcon = status == 'Approved' ? Icons.check_circle : status == 'Rejected' ? Icons.cancel : Icons.hourglass_empty;
    
    return InkWell(
      onTap: () => context.push('/leave/detail', extra: leave),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
           color: Colors.white,
           borderRadius: BorderRadius.circular(12),
           boxShadow: [
             BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
           ],
        ),
        child: Column(
          children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('${leave.leaveType} Leave', style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 4),
                     Text('${leave.startDate} - ${leave.endDate}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                   ],
                 ),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     const Text('Duration', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 4),
                     Text('${leave.days} Days', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                   ],
                 ),
               ],
             ),
             const SizedBox(height: 16),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Row(
                   children: [
                     Icon(statusIcon, color: statusColor, size: 16),
                     const SizedBox(width: 6),
                     Text(status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w500)),
                   ],
                 ),
               ],
             )
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard({required String title, required String balance, required String booked, required Color color, required IconData icon}) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
         border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 8, color: color),
              const SizedBox(width: 4),
              Expanded(child: Text(title, style: TextStyle(fontSize: 10,  fontWeight: FontWeight.w600, color: Colors.grey.shade700), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(balance, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                  const Text('Balance', style: TextStyle(fontSize: 8, color: Colors.black)),
                ],
              ),
               Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(booked, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                  const Text('Booked', style: TextStyle(fontSize: 8, color: Colors.black)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
  
  Widget _buildTab(String text, int index, ThemeData theme) {
    bool isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? theme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              text, 
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey, 
                fontWeight: FontWeight.bold, 
                fontSize: 12
              )
            ),
          ),
        ),
      ),
    );
  }
}
