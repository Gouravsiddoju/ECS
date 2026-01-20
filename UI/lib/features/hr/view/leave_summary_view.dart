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
  int _selectedTabIndex = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<LeaveViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Stack(
        children: [
          // Blue Header Background
          Container(
            height: 280, // Extended height to prevent "white cut"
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
                  // Total Leave Card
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
                             children: [
                               _buildBalanceCard(
                                 title: 'Annual Vacations', 
                                 balance: '20', 
                                 booked: '0', 
                                 color: theme.primaryColor,
                                 icon: Icons.circle
                               ),
                               const SizedBox(width: 12),
                               _buildBalanceCard(
                                 title: 'Sick Vacations', 
                                 balance: '20', 
                                 booked: '4', 
                                 color: Colors.cyan,
                                 icon: Icons.circle
                               ),
                               const SizedBox(width: 12),
                               _buildBalanceCard(
                                 title: 'Unpaid Vacations', 
                                 balance: '20', 
                                 booked: '0', 
                                 color: Colors.amber,
                                 icon: Icons.circle
                               ),
                             ],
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
                               _buildTab('Review', 0, theme),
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
                      const Text('18 September 2025', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Leave List Items
                  _buildLeaveHistoryCard(context, theme),
                   const SizedBox(height: 12),
                  _buildLeaveHistoryCard(context, theme),

                  const SizedBox(height: 100), // Space for bottom button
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
                onPressed: () => context.push('/leave/new'),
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
  
  Widget _buildLeaveHistoryCard(BuildContext context, ThemeData theme) {
    return InkWell(
      onTap: () => context.push('/leave/detail'),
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
                 const Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('Leave Date', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                     SizedBox(height: 4),
                     Text('20 Sept - 22 Sept', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                   ],
                 ),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     const Text('Total Leave', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 4),
                     Text('2 Days', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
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
                     Icon(Icons.check_circle, color: Colors.green.shade400, size: 16),
                     const SizedBox(width: 6),
                     Text('Approved at 19 Sept 2024', style: TextStyle(color: Colors.green.shade400, fontSize: 11, fontWeight: FontWeight.w500)),
                   ],
                 ),
                  Row(
                   children: [
                     const Text('By', style: TextStyle(color: Colors.black, fontSize: 11)),
                     const SizedBox(width: 6),
                     Container(
                       padding: const EdgeInsets.all(2),
                       decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                        child: const Icon(Icons.person, size: 10, color: Colors.white),
                     ),
                     const SizedBox(width: 4),
                     const Text('Hashem', style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
                   ],
                 ),
               ],
             )
          ],
        ),
      ),
    );
  }
}
