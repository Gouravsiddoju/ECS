import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/language_viewmodel.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'features/hr/viewmodel/leave_viewmodel.dart';
import 'features/hr/viewmodel/payroll_viewmodel.dart';
import 'features/hr/model/leave_request.dart';
import 'features/hr/model/payslip.dart';
import 'features/finance/viewmodel/finance_viewmodel.dart';
import 'features/finance/model/approval_item.dart';
import 'features/hr/viewmodel/profile_viewmodel.dart';

import 'features/auth/view/login_view.dart';
import 'features/dashboard/view/dashboard_view.dart';
import 'features/hr/view/leave_summary_view.dart';
import 'features/hr/view/leave_request_view.dart';
import 'features/hr/view/attendance_records_view.dart';
import 'features/hr/view/profile_view.dart';
import 'features/hr/view/payslip_list_view.dart';
import 'features/hr/view/payslip_detail_view.dart';
import 'features/approval/view/approval_inbox_view.dart';
import 'features/finance/view/reimbursement_view.dart';
import 'features/hr/view/personal_data_view.dart';
import 'features/hr/view/employment_details_view.dart';
import 'features/auth/view/change_password_view.dart';
import 'features/finance/view/payroll_tax_view.dart';
import 'features/settings/view/settings_view.dart';
import 'features/settings/view/help_view.dart';
import 'features/hr/view/leave_detail_view.dart';
import 'l10n/app_localizations.dart';
import 'core/api/api_service.dart';
import 'features/hr/viewmodel/hr_letter_viewmodel.dart';
import 'features/hr/view/hr_letters_view.dart';

// ... imports

void main() {
  final config = AppConfig(
    appName: 'Royal Group HR',
    flavor: AppFlavor.royalGroup,
    apiBaseUrl: 'https://api.royalgroup.com',
  );

  runApp(
    AppConfigProvider(
      config: config,
      child: const RoyalGroupApp(),
    ),
  );
}

class RoyalGroupApp extends StatelessWidget {
  const RoyalGroupApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    // Create ApiService instance
    final apiService = ApiService(config!); // Assume config is available

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(apiService)),
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => LeaveViewModel(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => FinanceViewModel(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => LanguageViewModel()),
        ChangeNotifierProvider(create: (_) => HRLetterViewModel(apiService)),
        ChangeNotifierProvider(create: (_) => PayrollViewModel(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => ProfileViewModel(apiService)..fetchProfile()),
      ],
      child: Builder(
        builder: (context) {
          final languageViewModel = context.watch<LanguageViewModel>();
          final router = _buildRouter(context);
          
          return MaterialApp.router(
            title: config?.appName ?? 'Royal Group App',
            debugShowCheckedModeBanner: false,
            theme: config != null 
                ? AppTheme.getTheme(config.flavor) 
                : AppTheme.royalGroupTheme,
            
            // Localization
            locale: languageViewModel.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'), // English
              Locale('ar'), // Arabic
            ],
            
            routerConfig: router,
          );
        }
      ),
    );
  }

  GoRouter _buildRouter(BuildContext context) {
    return GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardView(),
        ),
        GoRoute(
          path: '/leave/summary',
          builder: (context, state) => const LeaveSummaryView(),
        ),
        GoRoute(
          path: '/leave/new',
          builder: (context, state) => const LeaveRequestView(),
        ),
        GoRoute(
          path: '/leave/detail',
          builder: (context, state) {
            final leave = state.extra as LeaveRequest?;
            return LeaveDetailView(leave: leave);
          },
        ),
        GoRoute(
          path: '/attendance',
          builder: (context, state) => const AttendanceRecordsView(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileView(),
        ),
        GoRoute(
          path: '/payslips',
          builder: (context, state) => const PayslipListView(),
        ),
        GoRoute(
          path: '/payslip/detail',
          builder: (context, state) {
            final payslip = state.extra as Payslip;
            return PayslipDetailView(payslip: payslip);
          },
        ),
        GoRoute(
          path: '/approvals',
          builder: (context, state) => const ApprovalInboxView(),
        ),
        GoRoute(
          path: '/hr-letters',
          builder: (context, state) => HRLettersView(),
        ),
        GoRoute(
          path: '/reimbursement',
          builder: (context, state) => const ReimbursementView(),
        ),
        GoRoute(
          path: '/profile/personal',
          builder: (context, state) => const PersonalDataView(),
        ),
        GoRoute(
          path: '/profile/employment',
          builder: (context, state) => const EmploymentDetailsView(),
        ),
        GoRoute(
          path: '/profile/password',
          builder: (context, state) => const ChangePasswordView(),
        ),
        GoRoute(
          path: '/profile/payroll',
          builder: (context, state) => const PayrollTaxView(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsView(),
        ),
         GoRoute(
          path: '/help',
          builder: (context, state) => const HelpView(),
        ),
      ],
      redirect: (context, state) {
        final authViewModel = context.read<AuthViewModel>();
        final loggingIn = state.uri.toString() == '/login';
        
        // Simple Auth Guard
        if (authViewModel.state != AuthState.authenticated && !loggingIn) {
          return '/login';
        }
        
        // If already logged in, go to dashboard
         if (authViewModel.state == AuthState.authenticated && loggingIn) {
          return '/dashboard';
        }
        
        return null;
      },
    );
  }
}
