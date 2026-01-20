import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';
import '../viewmodel/profile_viewmodel.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(ApiService(config!))..fetchProfile(),
      child: const _ProfileViewContent(),
    );
  }
}

class _ProfileViewContent extends StatelessWidget {
  const _ProfileViewContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ProfileViewModel>();
    final l10n = AppLocalizations.of(context)!;

    if (viewModel.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final employee = viewModel.employee;

    // Use a Stack to achieve the "Overlapping Avatar" effect
    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: theme.primaryColor, size: 20),
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: const Text('My Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 1. White Body Container (bottom layer)
          Container(
            margin: const EdgeInsets.only(top: 80), // Push down to make room for avatar half-overlap
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24), // Top padding for avatar overlap
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Name & Title
                  Text(
                    employee?.name ?? 'Employee Name',
                     style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    employee?.position ?? 'Job Title',
                    style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.w600),
                  ),
                  
                  const SizedBox(height: 30),

                  // CONTACT Section
                  _buildSectionHeader('CONTACT'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50], // Light background for contact block
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildContactRow(Icons.email_outlined, employee?.email ?? 'Unknown'),
                        const SizedBox(height: 12),
                        _buildContactRow(Icons.location_on_outlined, 'Cairo, Egypt'), // Hardcoded as per screenshot implication
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // ACCOUNT Section
                  _buildSectionHeader('ACCOUNT'), // Consider localizing headers too if needed, or keeping uppercase generic
                  _buildMenuTile(context, Icons.person_outline, l10n.profilePersonalData, '/profile/personal'),
                  _buildMenuTile(context, Icons.lock_outline, l10n.profileChangePassword, '/profile/password'),
                  _buildMenuTile(context, Icons.receipt_long_outlined, l10n.profilePayroll, '/profile/payroll'),

                  const SizedBox(height: 24),

                  // SETTINGS Section
                  _buildSectionHeader('SETTINGS'),
                  _buildMenuTile(context, Icons.settings_outlined, l10n.profileSettings, '/settings'),
                  _buildMenuTile(context, Icons.help_outline, l10n.profileHelp, '/help'),
                  
                  const SizedBox(height: 10),
                  
                  // Logout
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.logout, color: Colors.red, size: 20),
                    ),
                    title: Text(l10n.profileLogout, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                    onTap: () {
                       context.read<AuthViewModel>().logout();
                       context.go('/login');
                    },
                  ),
                ],
              ),
            ),
          ),

          // 2. Floating Profile Avatar (top layer)
          Positioned(
            top: 20, // Overlaps the white container's top edge (top: 80)
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[200],
                // Placeholder image from pravatar.cc or asset if available
                 backgroundImage: employee?.avatarUrl != null 
                    ? NetworkImage(employee!.avatarUrl) 
                    : const NetworkImage('https://i.pravatar.cc/300'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Text(
          title, 
          style: const TextStyle(
            color: Colors.grey, 
            fontSize: 12, 
            fontWeight: FontWeight.bold, 
            letterSpacing: 1.2
          )
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500))),
      ],
    );
  }

  Widget _buildMenuTile(BuildContext context, IconData icon, String title, String route) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.blueGrey),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () => context.push(route),
    );
  }
}
