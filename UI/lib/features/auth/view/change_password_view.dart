import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/common_widgets.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const CustomTextField(
              label: 'Current Password',
              hint: 'Enter your current password',
              isPassword: true,
              prefixIcon: Icon(Icons.lock_outline),
            ),
            const SizedBox(height: 16),
            const CustomTextField(
              label: 'New Password',
              hint: 'Enter your new password',
              isPassword: true,
              prefixIcon: Icon(Icons.lock_reset),
            ),
            const SizedBox(height: 16),
            const CustomTextField(
              label: 'Confirm Password',
              hint: 'Re-enter your new password',
              isPassword: true,
              prefixIcon: Icon(Icons.lock_reset),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password updated successfully!')),
                  );
                  context.pop();
                },
                child: const Text('Update Password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
