import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodel/auth_viewmodel.dart';
import 'widgets/otp_dialog.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController(text: 'demo@royalgroup.com');
  final _passwordController = TextEditingController(text: 'password');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = AppConfigProvider.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Consumer<AuthViewModel>(
        builder: (context, viewModel, child) {
          // Listeners are handled by the parent widget or previous block, 
          // but we ensure the body content is updated.
          
          // Re-adding listeners here for safety if they were in the replaced block
           if (viewModel.state == AuthState.authenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
               context.go('/dashboard');
            });
          }
          
          if (viewModel.state == AuthState.mfaRequired && !Navigator.canPop(context)) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
               showDialog(
                 context: context,
                 barrierDismissible: false,
                 builder: (context) => OtpDialog(viewModel: viewModel),
               );
             });
          }

          if (viewModel.state == AuthState.error) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(viewModel.errorMessage ?? 'Error'), backgroundColor: Colors.red),
               );
             });
          }

          return Stack(
            children: [
              // 1. Blue Background Layer (Top)
              Container(
                color: theme.primaryColor,
                width: double.infinity,
                height: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     // Logo
                    Row(
                      children: [
                        // Dots Circle Icon (Approximation)
                        Icon(Icons.bubble_chart, color: Colors.white, size: 30), 
                        const SizedBox(width: 8),
                         Text(
                          config?.appName.toUpperCase() ?? 'ROYAL GROUP',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // Title
                    const Text(
                      'Welcome to the Royal\nGroup App',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Subtitle
                    Text(
                      'Royal Group delivers efficient solutions, constantly innovating to meet client needs.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. White Bottom Sheet Layer
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.65,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        CustomTextField(
                          label: 'Email',
                          controller: _emailController,
                          hint: 'My Email',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.email_outlined, color: Colors.blueGrey, size: 20),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Password',
                          controller: _passwordController,
                          isPassword: true,
                          hint: 'My Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: Colors.blueGrey, size: 20),
                          suffixIcon: const Icon(Icons.visibility_off_outlined, color: Colors.grey, size: 20),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: true, 
                                    onChanged: (_) {}, 
                                    activeColor: theme.primaryColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('Remember Me', style: TextStyle(fontWeight: FontWeight.w600)),
                              ],
                            ),
                            TextButton(
                              onPressed: () {},
                              child: Text('Forgot Password', style: TextStyle(color: theme.primaryColor)),
                            )
                          ],
                        ),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: 'Sign In',
                          isLoading: viewModel.state == AuthState.loading,
                          onPressed: () {
                            viewModel.login(_emailController.text, _passwordController.text);
                          },
                          backgroundColor: theme.primaryColor,
                        ),
                        const SizedBox(height: 24),
                        
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('Try another method', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Google Button
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.g_mobiledata, color: Colors.white),
                          label: const Text('Login with Google'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F2937), // Dark Grey/Black
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Facebook Button
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.facebook, color: Colors.white),
                          label: const Text('Login with Facebook'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1877F2), // Facebook Blue
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Don't have an account? ", style: TextStyle(color: Colors.grey[600])),
                            GestureDetector(
                              onTap: () {},
                              child: Text("Sign Up Here", style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
