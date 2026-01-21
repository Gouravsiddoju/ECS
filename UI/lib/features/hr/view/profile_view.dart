import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';
import '../viewmodel/profile_viewmodel.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../../l10n/app_localizations.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // Rely on global provider
    return const _ProfileViewContent();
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

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Collapsing Header with Avatar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: theme.primaryColor,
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
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () => _showEditDialog(context, employee),
              ),
            ],
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                // Calculate how much the header has collapsed (0.0 = fully expanded, 1.0 = fully collapsed)
                final expandRatio = ((constraints.maxHeight - kToolbarHeight) / (220 - kToolbarHeight)).clamp(0.0, 1.0);
                
                return FlexibleSpaceBar(
                  centerTitle: true,
                  title: AnimatedOpacity(
                    opacity: expandRatio < 0.3 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Text('My Profile', style: TextStyle(fontSize: 16)),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.9)],
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          // Avatar with hero animation
                          Hero(
                            tag: 'profile-avatar',
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: 45,
                                backgroundColor: Colors.grey[200],
                                backgroundImage: employee?.avatarUrl != null 
                                    ? NetworkImage(employee!.avatarUrl) 
                                    : const NetworkImage('https://i.pravatar.cc/300'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            employee?.name ?? 'Employee Name',
                            style: const TextStyle(
                              fontSize: 20, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            employee?.position ?? 'Job Title',
                            style: const TextStyle(
                              color: Colors.white70, 
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CONTACT Section
                  _buildSectionHeader('CONTACT'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildContactRow(Icons.email_outlined, employee?.email ?? 'Unknown'),
                        const SizedBox(height: 12),
                        _buildContactRow(Icons.location_on_outlined, 'Cairo, Egypt'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // ACCOUNT Section
                  _buildSectionHeader('ACCOUNT'),
                  _buildMenuTile(context, Icons.person_outline, l10n.profilePersonalData, '/profile/personal'),
                  _buildMenuTile(context, Icons.work_outline, 'Employment Details', '/profile/employment'),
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
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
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

  void _showEditDialog(BuildContext context, dynamic employee) {
    final emailController = TextEditingController(text: employee?.email);
    // Add phone controller if we had phone in the model

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email Address'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<ProfileViewModel>().updateProfile({
                'email': emailController.text,
              });
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? 'Profile Updated' : 'Update Failed')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
