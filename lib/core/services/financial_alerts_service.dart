import '../../models/budget_model.dart';
import '../../models/goal_model.dart';
import '../../models/transaction_model.dart';
import 'notification_service.dart';
import 'settings_service.dart';

enum AlertType { danger, warning, info }

class FinancialAlert {
  final String title;
  final String description;
  final AlertType type;
  final DateTime generatedAt;

  FinancialAlert({
    required this.title,
    required this.description,
    required this.type,
    required this.generatedAt,
  });
}

class FinancialAlertsService {
  static List<FinancialAlert> generateAlerts({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) {
    final now = DateTime.now();
    final currentMonthTransactions = _filterByMonth(transactions, now);
    final previousMonthTransactions = _filterByMonth(
      transactions,
      DateTime(now.year, now.month - 1),
    );

    final totalIncome = currentMonthTransactions
        .where((transaction) => !transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final totalExpense = currentMonthTransactions
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final alerts = <FinancialAlert>[];

    if (totalExpense > totalIncome) {
      alerts.add(
        _createAlert(
          title: 'Balance negativo',
          description: 'Tus gastos superan tus ingresos este mes.',
          type: AlertType.danger,
          generatedAt: now,
        ),
      );
      if (SettingsService.notificationsEnabledNotifier.value) {
        NotificationService.showNotification(
          id: now.microsecond,
          title: 'Balance negativo',
          body: 'Tus gastos superan tus ingresos este mes.',
        );
      }
    }

    alerts.addAll(_budgetAlerts(budgets, currentMonthTransactions, now));
    alerts.addAll(_goalAlerts(goals, now));

    if (_hasNoRecentActivity(transactions, now)) {
      alerts.add(
        _createAlert(
          title: 'Sin actividad',
          description: 'No has registrado movimientos recientemente.',
          type: AlertType.info,
          generatedAt: now,
        ),
      );
      if (SettingsService.notificationsEnabledNotifier.value) {
        NotificationService.showNotification(
          id: now.microsecond + 1,
          title: 'Sin actividad',
          body: 'No has registrado movimientos recientemente.',
        );
      }
    }

    if (_hasSpendingSurge(
      currentMonthTransactions,
      previousMonthTransactions,
    )) {
      alerts.add(
        _createAlert(
          title: 'Incremento fuerte de gastos',
          description: 'Tus gastos aumentaron significativamente este mes.',
          type: AlertType.warning,
          generatedAt: now,
        ),
      );
      if (SettingsService.notificationsEnabledNotifier.value) {
        NotificationService.showNotification(
          id: now.microsecond + 2,
          title: 'Incremento fuerte de gastos',
          body: 'Tus gastos aumentaron significativamente este mes.',
        );
      }
    }

    return alerts;
  }

  static bool _hasNoRecentActivity(
    List<TransactionModel> transactions,
    DateTime now,
  ) {
    if (transactions.isEmpty) {
      return true;
    }

    final lastTransaction = transactions
        .map((transaction) => transaction.date)
        .reduce((value, element) => value.isAfter(element) ? value : element);

    return now.difference(lastTransaction).inDays > 7;
  }

  static bool _hasSpendingSurge(
    List<TransactionModel> current,
    List<TransactionModel> previous,
  ) {
    final currentExpense = current
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final previousExpense = previous
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    if (previousExpense == 0) {
      return false;
    }

    return currentExpense > previousExpense * 1.2;
  }

  static List<FinancialAlert> _budgetAlerts(
    List<BudgetModel> budgets,
    List<TransactionModel> transactions,
    DateTime now,
  ) {
    final alerts = <FinancialAlert>[];
    final expensesByCategory = <String, double>{};

    for (final transaction in transactions) {
      if (!transaction.isExpense) continue;
      expensesByCategory.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    for (final budget in budgets) {
      final spent = expensesByCategory[budget.category] ?? 0.0;
      if (budget.limit <= 0) continue;

      if (spent > budget.limit) {
        alerts.add(
          _createAlert(
            title: 'Presupuesto excedido',
            description: 'Has excedido el presupuesto de ${budget.category}.',
            type: AlertType.danger,
            generatedAt: now,
          ),
        );
      } else {
        final percentUsed = (spent / budget.limit) * 100;
        if (percentUsed >= 90) {
          alerts.add(
            _createAlert(
              title: 'Presupuesto crítico',
              description:
                  'Has utilizado el ${percentUsed.toStringAsFixed(0)}% de tu presupuesto de ${budget.category}.',
              type: AlertType.warning,
              generatedAt: now,
            ),
          );
        }
      }
    }

    return alerts;
  }

  static List<FinancialAlert> _goalAlerts(List<GoalModel> goals, DateTime now) {
    final alerts = <FinancialAlert>[];

    for (final goal in goals) {
      if (goal.targetAmount <= 0) continue;
      final progress = goal.savedAmount / goal.targetAmount;
      if (progress >= 0.9 && progress < 1.0) {
        alerts.add(
          _createAlert(
            title: 'Meta próxima',
            description: 'Tu meta ${goal.title} está muy cerca de completarse.',
            type: AlertType.warning,
            generatedAt: now,
          ),
        );
      }
    }

    return alerts;
  }

  static List<TransactionModel> _filterByMonth(
    List<TransactionModel> transactions,
    DateTime monthDate,
  ) {
    return transactions.where((transaction) {
      return transaction.date.month == monthDate.month &&
          transaction.date.year == monthDate.year;
    }).toList();
  }

  static FinancialAlert _createAlert({
    required String title,
    required String description,
    required AlertType type,
    required DateTime generatedAt,
  }) {
    return FinancialAlert(
      title: title,
      description: description,
      type: type,
      generatedAt: generatedAt,
    );
  }
}
