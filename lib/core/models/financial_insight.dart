import 'package:flutter/material.dart';

enum InsightType { success, warning, info }

class FinancialInsight {
  final String title;
  final String description;
  final InsightType type;
  final IconData icon;

  FinancialInsight({
    required this.title,
    required this.description,
    required this.type,
    required this.icon,
  });
}
