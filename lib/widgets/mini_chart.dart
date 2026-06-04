import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/layout/responsive.dart';
// theme-aware colors

class MiniChart extends StatelessWidget {
  final double income;
  final double expense;

  const MiniChart({super.key, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    // Normalize to percentages of total (0-100) so chart always fits
    final total = income + expense;
    final safeTotal = total == 0 ? 1 : total;

    final percIncome = (income / safeTotal) * 100;
    final percExpense = (expense / safeTotal) * 100;

    return Container(
      height: 220,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  return Text('${value.toInt()}%');
                },
              ),
            ),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() == 0) return const Text('Ingreso');
                  return const Text('Gasto');
                },
              ),
            ),
          ),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: percIncome,
                  width: 40,
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: percExpense,
                  width: 40,
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(12),
                ),
              ],
            ),
          ],
          maxY: 100,
        ),
      ),
    );
  }
}
