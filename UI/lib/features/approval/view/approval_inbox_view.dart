import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/approval_viewmodel.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../hr/model/leave_request.dart';

class ApprovalInboxView extends StatefulWidget {
  const ApprovalInboxView({super.key});

  @override
  State<ApprovalInboxView> createState() => _ApprovalInboxViewState();
}

class _ApprovalInboxViewState extends State<ApprovalInboxView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().currentUser;
    int tabCount = 1; // Default: HR
    
    if (user?.isManager == true) tabCount = 3; // HR + Procurement + Finance
    
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    final user = context.watch<AuthViewModel>().currentUser;
    
    // Fetch data on creation
    return ChangeNotifierProvider(
      create: (_) => ApprovalViewModel(apiService: ApiService(config!))..fetchPendingApprovals(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(context, user),
        body: Consumer<ApprovalViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                if (user?.isManager == true) _buildTabBar(),
                _buildToolbar(context, viewModel),
                Expanded(
                  child: user?.isManager == true 
                      ? TabBarView(
                          controller: _tabController,
                          children: [
                            _buildRequestList(viewModel.pendingRequests.where((r) => r.type.contains('Leave') || r.type.contains('Document')).toList(), viewModel),
                            _buildRequestList(viewModel.pendingRequests.where((r) => r.type.contains('Purchase')).toList(), viewModel),
                            _buildRequestList(viewModel.pendingRequests.where((r) => r.type.contains('Expense') || r.type.contains('Invoice')).toList(), viewModel),
                          ],
                        )
                      : _buildRequestList(viewModel.pendingRequests, viewModel),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, dynamic user) {
    final theme = Theme.of(context);
    return AppBar(
      title: Text('Approvals', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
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
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'delegate') {
              _showDelegationDialog(context);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'delegate',
              child: Row(
                children: [
                  Icon(Icons.person_add, size: 20),
                  SizedBox(width: 8),
                  Text('Delegate Authority'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.grey,
        indicatorColor: Colors.blue,
        tabs: const [
          Tab(text: 'HR'),
          Tab(text: 'Procurement'),
          Tab(text: 'Finance'),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, ApprovalViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {},
            ),
          ),
          // Bulk Approve Logic can be re-enabled if needed
        ],
      ),
    );
  }

  Widget _buildRequestList(List<dynamic> requests, ApprovalViewModel viewModel) {
    if (requests.isEmpty) {
      return Center(child: Text('No pending requests', style: TextStyle(color: Colors.grey.shade500)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index]; // ApprovalRequest object
        final id = request.id;
        
        return _buildRequestCard(request, viewModel);
      },
    );
  }

  Widget _buildRequestCard(dynamic request, ApprovalViewModel viewModel) { // Type as dynamic or ApprovalRequest
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: () {
          if (request.type.contains('Leave')) {
             // Map ApprovalRequest to LeaveRequest for Detail View
             // Parsing details string like "Annual Leave (5 Days)"
             int days = 0;
             try {
                final parts = request.details.split('(');
                if (parts.length > 1) {
                  days = int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                }
             } catch (_) {}

             final leaveRequest = LeaveRequest(
               id: request.id,
               leaveType: request.rawData['leave_type_id'] ?? request.type,
               startDate: request.rawData['start_date'] ?? request.date,
               endDate: request.rawData['end_date'] ?? 'See Details',
               status: request.status,
               days: request.rawData['duration'] ?? days,
             );
             
             context.push('/leave/detail', extra: leaveRequest).then((_) {
               // Refresh list on return in case action was taken
               viewModel.fetchPendingApprovals();
             });
          }
        },
        leading: CircleAvatar(
          backgroundColor: Colors.blue.withOpacity(0.1),
          child: const Icon(Icons.assignment_ind, color: Colors.blue, size: 20),
        ),
        title: Text(
          request.type,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${request.requesterName} • ${request.date}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 2),
            Text(request.details, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildActionButton(Icons.close, Colors.red, () async {
              await viewModel.rejectRequest(request.id);
            }),
            const SizedBox(width: 8),
            _buildActionButton(Icons.check, Colors.green, () async { 
              await viewModel.approveRequest(request.id);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: color, size: 18),
        onPressed: onPressed,
      ),
    );
  }



  void _showDelegationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delegate Authority'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Temporarily assign approval rights to another manager:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Select Manager',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'ahmed', child: Text('Ahmed Hassan')),
                DropdownMenuItem(value: 'sarah', child: Text('Sarah Ahmed')),
                DropdownMenuItem(value: 'ali', child: Text('Ali Khan')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Duration (days)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Delegation assigned successfully')),
              );
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }
}
