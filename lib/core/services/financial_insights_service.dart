import 'package:flutter/material.dart';

import '../models/financial_insight.dart';
import '../../models/budget_model.dart';
import '../../models/goal_model.dart';
import '../../models/transaction_model.dart';

class FinancialInsightsService {
  static List<FinancialInsight> generateInsights({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) {
    if (transactions.isEmpty && budgets.isEmpty && goals.isEmpty) {
      return [];
    }

    final now = DateTime.now();
    final currentMonthTransactions = transactions.where((transaction) {
      return transaction.date.month == now.month &&
          transaction.date.year == now.year;
    }).toList();

    final previousMonth = DateTime(now.year, now.month - 1);
    final previousMonthTransactions = transactions.where((transaction) {
      return transaction.date.month == previousMonth.month &&
          transaction.date.year == previousMonth.year;
    }).toList();

    final currentIncome = currentMonthTransactions
        .where((transaction) => !transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final currentExpense = currentMonthTransactions
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final previousExpense = previousMonthTransactions
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final insights = <FinancialInsight>[];

    final expenseByCategory = <String, double>{};
    for (final transaction in currentMonthTransactions) {
      if (!transaction.isExpense) continue;

      expenseByCategory.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    if (expenseByCategory.isNotEmpty) {
      final topCategory = expenseByCategory.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;

      insights.add(
        FinancialInsight(
          title: 'Categoría con mayor gasto',
          description: 'Tu categoría con mayor gasto este mes es $topCategory.',
          icon: Icons.category,
          type: InsightType.info,
        ),
      );
    }

    if (previousExpense > 0) {
      final difference =
          ((currentExpense - previousExpense) / previousExpense) * 100;
      final formattedChange = difference.abs().toStringAsFixed(0);

      insights.add(
        FinancialInsight(
          title: 'Variación de gastos',
          description: difference >= 0
              ? 'Tus gastos aumentaron un $formattedChange% respecto al mes pasado.'
              : 'Has reducido tus gastos un $formattedChange% respecto al mes anterior.',
          icon: difference >= 0 ? Icons.trending_up : Icons.trending_down,
          type: InsightType.info,
        ),
      );
    }

    if (currentIncome > currentExpense) {
      insights.add(
        FinancialInsight(
          title: 'Balance positivo',
          description: 'Mantienes un balance positivo este mes.',
          icon: Icons.thumb_up,
          type: InsightType.success,
        ),
      );
    } else if (currentExpense > currentIncome) {
      insights.add(
        FinancialInsight(
          title: 'Balance negativo',
          description: 'Tus gastos superan tus ingresos este mes.',
          icon: Icons.warning_amber_rounded,
          type: InsightType.warning,
        ),
      );
    }

    for (final budget in budgets) {
      final spent = currentMonthTransactions
          .where(
            (transaction) =>
                transaction.isExpense &&
                transaction.category == budget.category,
          )
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      if (budget.limit > 0) {
        final ratio = spent / budget.limit;

        if (ratio >= 1) {
          insights.add(
            FinancialInsight(
              title: 'Presupuesto excedido',
              description: 'Has excedido tu presupuesto de ${budget.category}.',
              icon: Icons.error_outline,
              type: InsightType.warning,
            ),
          );
        } else if (ratio >= 0.8) {
          insights.add(
            FinancialInsight(
              title: 'Presupuesto cercano al límite',
              description:
                  'Has utilizado el ${(ratio * 100).toStringAsFixed(0)}% de tu presupuesto de ${budget.category}.',
              icon: Icons.warning,
              type: InsightType.warning,
            ),
          );
        }
      }
    }

    for (final goal in goals) {
      if (goal.targetAmount <= 0) continue;
      final progress = (goal.savedAmount / goal.targetAmount) * 100;
      if (progress >= 100) {
        insights.add(
          FinancialInsight(
            title: 'Meta completada',
            description: '¡Felicidades! Has completado tu meta ${goal.title}.',
            icon: Icons.celebration,
            type: InsightType.success,
          ),
        );
      } else if (progress >= 75) {
        insights.add(
          FinancialInsight(
            title: 'Meta avanzada',
            description:
                'Tu meta ${goal.title} ya está completada en ${progress.toStringAsFixed(0)}%.',
            icon: Icons.flag,
            type: InsightType.success,
          ),
        );
      }
    }

    final recentThreshold = now.subtract(const Duration(days: 7));
    final recentTransactions = transactions.where(
      (transaction) => transaction.date.isAfter(recentThreshold),
    );

    if (transactions.isNotEmpty && recentTransactions.isEmpty) {
      insights.add(
        FinancialInsight(
          title: 'Sin actividad reciente',
          description: 'No has registrado movimientos recientemente.',
          icon: Icons.history_toggle_off,
          type: InsightType.warning,
        ),
      );
    }

    if (insights.isEmpty) {
      return [];
    }

    insights.sort((a, b) {
      final order = {
        InsightType.warning: 0,
        InsightType.success: 1,
        InsightType.info: 2,
      };
      return order[a.type]!.compareTo(order[b.type]!);
    });

    return insights.take(5).toList();
  }
}
