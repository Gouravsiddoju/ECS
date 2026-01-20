import 'package:flutter/material.dart';
import 'dashboard_item.dart';
import '../../auth/viewmodel/user_model.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DashboardViewModel extends ChangeNotifier {
  List<DashboardItem> getMenuItems(BuildContext context, User? user) {
    if (user == null) return [];
    final l10n = AppLocalizations.of(context)!;

    final items = <DashboardItem>[
      DashboardItem(
        title: l10n.menuProfile, 
        icon: Icons.person_outline, 
        route: '/profile'
      ),
      DashboardItem(
        title: l10n.menuAbsence, 
        icon: Icons.calendar_today_outlined, 
        route: '/leave'
      ),
      DashboardItem(
        title: l10n.menuPayslip, 
        icon: Icons.receipt_long_outlined, 
        route: '/payslip'
      ),
      DashboardItem(
        title: l10n.menuHrLetters, 
        icon: Icons.description_outlined, 
        route: '/hr-letters'
      ),
      DashboardItem(
        title: l10n.menuReimbursement, 
        icon: Icons.attach_money, 
        route: '/reimbursement'
      ),
    ];

    // Role-Based Additions
    if (user.isManager || user.isHr) {
      items.add(DashboardItem(
        title: l10n.menuApproval, 
        icon: Icons.check_circle_outline, 
        route: '/approval'
      ));
    }
    
    // Future Finance Role Logic
    // if (user.isFinance) { ... }

    return items;
  }
}
