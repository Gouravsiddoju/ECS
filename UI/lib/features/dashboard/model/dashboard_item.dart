import 'package:flutter/material.dart';

class DashboardItem {
  final String title;
  final IconData icon;
  final String route;
  final Color? color;

  const DashboardItem({
    required this.title,
    required this.icon,
    required this.route,
    this.color,
  });
}
