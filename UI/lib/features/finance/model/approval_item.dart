import 'package:flutter/material.dart';

enum ApprovalType { finance, procurement, hr }
enum ApprovalStatus { pending, approved, rejected }

class ApprovalItem {
  final String id;
  final ApprovalType type;
  final String title; // Supplier Name or Requester Name
  final String subtitle; // Description or dates
  final double amount;
  final String date;
  final ApprovalStatus status;
  
  // Details
  final List<LineItem> lineItems;
  final double vat;
  final double totalAmount;

  ApprovalItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    this.status = ApprovalStatus.pending,
    this.lineItems = const [],
    this.vat = 0,
    this.totalAmount = 0,
  });
}

class LineItem {
  final String description;
  final int quantity;
  final double unitPrice;
  final double total;
  final String uom;

  LineItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.uom = 'EA',
  });
}
