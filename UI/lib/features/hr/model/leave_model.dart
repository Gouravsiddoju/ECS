import 'package:flutter/material.dart';

enum LeaveStatus { approved, pending, rejected }

class LeaveRequest {
  final String id;
  final String category; // e.g., Vacation, Sick
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final LeaveStatus status;
  final String? delegateName;

  LeaveRequest({
    required this.id,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.status,
    this.delegateName,
  });
}
