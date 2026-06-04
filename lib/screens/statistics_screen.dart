import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_layout.dart';
import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/financial_alerts_service.dart';
import '../core/services/financial_health_service.dart';
import '../core/services/financial_insights_service.dart';
import '../core/services/goal_projection_service.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../widgets/financial_alert_card.dart';
import '../widgets/financial_health_card.dart';
import '../widgets/goal_projection_card.dart';
import '../widgets/insight_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime selectedMonth = DateTime.now();

  final months = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  List<TransactionModel> getMonthlyTransactions(
    List<TransactionModel> transactions,
  ) {
    return transactions.where((transaction) {
      return transaction.date.month == selectedMonth.month &&
          transaction.date.year == selectedMonth.year;
    }).toList();
  }

  Map<String, double> getExpensesByCategory(
    List<TransactionModel> transactions,
  ) {
    final Map<String, double> categoryTotals = {};

    for (final transaction in transactions) {
      if (!transaction.isExpense) continue;

      categoryTotals.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    return categoryTotals;
  }

  double calculateMonthExpenses(List<TransactionModel> transactions) {
    double total = 0;

    for (final transaction in transactions) {
      if (transaction.isExpense) {
        total += transaction.amount;
      }
    }

    return total;
  }

  List<TransactionModel> getPreviousMonthTransactions(
    List<TransactionModel> allTransactions,
  ) {
    final previousMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);

    return allTransactions.where((transaction) {
      return transaction.date.month == previousMonth.month &&
          transaction.date.year == previousMonth.year;
    }).toList();
  }

  String generateTrendMessage({
    required double current,
    required double previous,
  }) {
    if (previous == 0) {
      return 'No hay datos suficientes.';
    }

    final difference = ((current - previous) / previous) * 100;

    if (difference > 0) {
      return 'Tus gastos aumentaron ${difference.toStringAsFixed(1)}% respecto al mes anterior.';
    }

    if (difference < 0) {
      return 'Tus gastos disminuyeron ${difference.abs().toStringAsFixed(1)}% respecto al mes anterior.';
    }

    return 'Tus gastos se mantuvieron igual que el mes anterior.';
  }

  bool isShowingCurrentMonth() {
    final now = DateTime.now();
    return selectedMonth.year == now.year && selectedMonth.month == now.month;
  }

  String getTopCategory(Map<String, double> categories) {
    if (categories.isEmpty) return 'Sin datos';

    return categories.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  String buildTrendMessage(
    double currentIncome,
    double currentExpense,
    double previousIncome,
    double previousExpense,
  ) {
    if (previousIncome == 0 && previousExpense == 0) {
      return 'No hay datos del mes anterior para comparar.';
    }

    final incomeChange = previousIncome == 0
        ? 1.0
        : (currentIncome - previousIncome) / previousIncome;
    final expenseChange = previousExpense == 0
        ? 1.0
        : (currentExpense - previousExpense) / previousExpense;

    if (expenseChange.abs() > incomeChange.abs()) {
      if (expenseChange < 0) {
        return 'Gastaste ${((expenseChange.abs()) * 100).toStringAsFixed(0)}% menos que el mes pasado';
      }
      return 'Gastaste ${((expenseChange) * 100).toStringAsFixed(0)}% más que el mes pasado';
    }

    if (incomeChange >= 0) {
      return 'Tus ingresos aumentaron ${((incomeChange) * 100).toStringAsFixed(0)}%';
    }

    return 'Tus ingresos bajaron ${((incomeChange.abs()) * 100).toStringAsFixed(0)}%';
  }

  @override
  Widget build(BuildContext context) {
    final transactionBox = Hive.box<TransactionModel>('transactions');
    final currency = AuthService.currentUser?.currency ?? '\$';

    return ValueListenableBuilder(
      valueListenable: transactionBox.listenable(),
      builder: (context, Box<TransactionModel> box, _) {
        final currentUserId = AuthService.currentUser?.id;
        final allTransactions = box.values
            .where((transaction) => transaction.userId == currentUserId)
            .toList();
        final budgetBox = Hive.box<BudgetModel>('budgets');
        final goalBox = Hive.box<GoalModel>('goals');
        final budgets = budgetBox.values
            .where((budget) => budget.userId == currentUserId)
            .toList();
        final goals = goalBox.values
            .where((goal) => goal.userId == currentUserId)
            .toList();
        final insights = FinancialInsightsService.generateInsights(
          transactions: allTransactions,
          budgets: budgets,
          goals: goals,
        );
        final alerts = FinancialAlertsService.generateAlerts(
          transactions: allTransactions,
          budgets: budgets,
          goals: goals,
        );
        final projections = GoalProjectionService.generateProjections(
          goals: goals,
          transactions: allTransactions,
        );
        final healthResult = FinancialHealthService.evaluate(
          transactions: allTransactions,
          budgets: budgets,
          goals: goals,
        );
        final transactions = getMonthlyTransactions(allTransactions);

        double income = 0;
        double expense = 0;

        for (var transaction in transactions) {
          if (transaction.isExpense) {
            expense += transaction.amount;
          } else {
            income += transaction.amount;
          }
        }

        final total = income + expense;
        final previousTransactions = getPreviousMonthTransactions(
          allTransactions,
        );

        final currentExpenses = calculateMonthExpenses(transactions);
        final previousExpenses = calculateMonthExpenses(previousTransactions);

        final categories = getExpensesByCategory(transactions);
        final topCategory = getTopCategory(categories);
        final trend = generateTrendMessage(
          current: currentExpenses,
          previous: previousExpenses,
        );

        final textColor = Theme.of(context).textTheme.bodyLarge?.color;

        return SingleChildScrollView(
          child: AppPageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            selectedMonth = DateTime(
                              selectedMonth.year,
                              selectedMonth.month - 1,
                            );
                          });
                        },
                        icon: Icon(Icons.chevron_left, color: textColor),
                      ),

                      Expanded(
                        child: Center(
                          child: Text(
                            '${months[selectedMonth.month - 1]} ${selectedMonth.year}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: isShowingCurrentMonth()
                            ? null
                            : () {
                                setState(() {
                                  selectedMonth = DateTime(
                                    selectedMonth.year,
                                    selectedMonth.month + 1,
                                  );
                                });
                              },
                        icon: Icon(
                          Icons.chevron_right,
                          color: isShowingCurrentMonth()
                              ? Theme.of(context).disabledColor
                              : textColor,
                        ),
                      ),

                      const SizedBox(width: 6),

                      TextButton(
                        onPressed: isShowingCurrentMonth()
                            ? null
                            : () {
                                setState(() {
                                  selectedMonth = DateTime.now();
                                });
                              },
                        child: Text(
                          'Hoy',
                          style: TextStyle(
                            color: isShowingCurrentMonth()
                                ? Theme.of(context).disabledColor
                                : Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppLayout.sectionSpacing),
                const Text(
                  'Resumen inteligente',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppLayout.smallSpacing),
                if (insights.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: AppLayout.cardPadding,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Todavía no hay suficiente información para generar análisis.',
                      style: TextStyle(fontSize: 14),
                    ),
                  )
                else
                  Column(
                    children: insights
                        .map((insight) => InsightCard(insight: insight))
                        .toList(),
                  ),
                SizedBox(height: AppSpacing.lg),
                const Text(
                  'Evaluación Financiera',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: AppSpacing.sm),
                FinancialHealthCard(result: healthResult),
                const SizedBox(height: 24),
                const Text(
                  'Centro de Alertas',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                if (alerts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'No hay alertas activas en este momento.',
                      style: TextStyle(fontSize: 14),
                    ),
                  )
                else
                  Column(
                    children: alerts
                        .map((alert) => FinancialAlertCard(alert: alert))
                        .toList(),
                  ),
                SizedBox(height: AppSpacing.lg),
                const Text(
                  'Proyecciones',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: AppSpacing.sm),
                if (projections.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Agrega metas de ahorro para ver las proyecciones.',
                      style: TextStyle(fontSize: 14),
                    ),
                  )
                else
                  Column(
                    children: projections
                        .map(
                          (projection) => GoalProjectionCard(
                            projection: projection,
                            currencySymbol: currency,
                          ),
                        )
                        .toList(),
                  ),
                SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ingresos',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$currency${income.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gastos',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$currency${expense.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Análisis mensual',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 240,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 60,
                            sections: [
                              PieChartSectionData(
                                value: income == 0 ? 1 : income,
                                title:
                                    '${total == 0 ? 0 : ((income / total) * 100).toStringAsFixed(0)}%',
                                color: Theme.of(context).colorScheme.primary,
                                radius: 80,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              PieChartSectionData(
                                value: expense == 0 ? 1 : expense,
                                title:
                                    '${total == 0 ? 0 : ((expense / total) * 100).toStringAsFixed(0)}%',
                                color: Theme.of(context).colorScheme.error,
                                radius: 80,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildLegend(
                            Theme.of(context).colorScheme.primary,
                            'Ingresos',
                          ),
                          _buildLegend(
                            Theme.of(context).colorScheme.error,
                            'Gastos',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gastos por categoría',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (categories.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'No hay gastos para este mes.',
                            style: TextStyle(color: textColor),
                          ),
                        )
                      else
                        ...categories.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                                Text(
                                  '$currency${entry.value.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Categoría principal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        topCategory,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tendencia mensual',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        trend,
                        style: TextStyle(fontSize: 16, color: textColor),
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final diffAmount = currentExpenses - previousExpenses;
                          final sign = diffAmount >= 0 ? '+' : '-';
                          final absStr = diffAmount.abs().toStringAsFixed(2);

                          return Text(
                            'Cambio absoluto: $sign$currency$absStr',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
