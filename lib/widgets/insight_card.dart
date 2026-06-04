import 'package:flutter/material.dart';

import '../core/constants/app_layout.dart';
import '../core/models/financial_insight.dart';

class InsightCard extends StatelessWidget {
  final FinancialInsight insight;

  const InsightCard({super.key, required this.insight});

  Color _cardColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    switch (insight.type) {
      case InsightType.warning:
        return cs.error.withValues(alpha: 0.12);
      case InsightType.success:
        return cs.primary.withValues(alpha: 0.10);
      case InsightType.info:
        return cs.secondary.withValues(alpha: 0.10);
    }
  }

  Color _iconColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    switch (insight.type) {
      case InsightType.warning:
        return cs.error;
      case InsightType.success:
        return cs.primary;
      case InsightType.info:
        return cs.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: AppLayout.cardPadding,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _cardColor(context),
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _iconColor(context).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(insight.icon, color: _iconColor(context), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  insight.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
