import 'package:flutter/material.dart';

import '../core/constants/app_layout.dart';
import '../core/services/goal_projection_service.dart';

class GoalProjectionCard extends StatelessWidget {
  final GoalProjectionResult projection;
  final String currencySymbol;

  const GoalProjectionCard({
    super.key,
    required this.projection,
    this.currencySymbol = '\$',
  });

  String _formattedAmount(double amount) {
    return '$currencySymbol${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = (projection.completionPercent * 100).toStringAsFixed(0);
    final remainingText = _formattedAmount(projection.remainingAmount);
    final estimated = projection.estimatedMonths > 0
        ? '${projection.estimatedMonths} ${projection.estimatedMonths == 1 ? 'mes' : 'meses'}'
        : 'N/A';
    final cardColor = projection.isCompleted
        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
        : Theme.of(context).cardColor;

    return Container(
      width: double.infinity,
      padding: AppLayout.cardPadding,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      projection.goalName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$progress% completado',
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                projection.isCompleted ? Icons.check_circle : Icons.flag,
                color: projection.isCompleted
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              _buildInfoItem(context, 'Faltante', remainingText),
              _buildInfoItem(context, 'Tiempo estimado', estimated),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            projection.message,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}
