import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodel/profile_viewmodel.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';

class EmploymentDetailsView extends StatelessWidget {
  const EmploymentDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(ApiService(config!))..fetchProfile(),
      child: const _EmploymentDetailsContent(),
    );
  }
}

class _EmploymentDetailsContent extends StatelessWidget {
  const _EmploymentDetailsContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ProfileViewModel>();

    if (viewModel.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final employee = viewModel.employee;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Employment Details', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('JOB DESCRIPTION'),
            const SizedBox(height: 16),
            _buildInfoCard([
              _buildInfoRow(Icons.work_outline, 'Job Title', employee?.position ?? 'Product Designer'),
              const Divider(),
              _buildInfoRow(Icons.apartment, 'Department', employee?.department ?? 'Information Technology'),
              const Divider(),
              _buildInfoRow(Icons.location_on_outlined, 'Location', 'Head Office - Cairo'),
              const Divider(),
              _buildInfoRow(Icons.person_outline, 'Manager', 'Ahmed Hassan'),
              const Divider(),
              _buildInfoRow(Icons.calendar_today, 'Date of Joining', '15 Jan 2020'),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('EMPLOYMENT STATUS'),
            const SizedBox(height: 16),
            _buildInfoCard([
              _buildInfoRow(Icons.badge_outlined, 'Employee Number', employee?.id ?? 'EMP-12345'),
              const Divider(),
              _buildInfoRow(Icons.verified_outlined, 'Employment Type', 'Full-Time Permanent'),
              const Divider(),
              _buildInfoRow(Icons.schedule, 'Working Hours', '9:00 AM - 5:00 PM'),
            ]),

            const SizedBox(height: 24),
            
            _buildSectionHeader('ORGANIZATIONAL HIERARCHY'),
            const SizedBox(height: 16),
            _buildInfoCard([
              _buildInfoRow(Icons.business, 'Company', 'Royal Group Holdings'),
              const Divider(),
              _buildInfoRow(Icons.corporate_fare, 'Division', 'Technology & Innovation'),
              const Divider(),
              _buildInfoRow(Icons.group_outlined, 'Team', 'Mobile Development'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.grey,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: Colors.blue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
