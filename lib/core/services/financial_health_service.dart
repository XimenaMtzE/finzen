import '../../models/budget_model.dart';
import '../../models/goal_model.dart';
import '../../models/transaction_model.dart';

class FinancialHealthResult {
  final int score;
  final String level;
  final String description;

  FinancialHealthResult({
    required this.score,
    required this.level,
    required this.description,
  });
}

class FinancialHealthService {
  static FinancialHealthResult evaluate({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    required List<GoalModel> goals,
  }) {
    final now = DateTime.now();
    final currentMonthTransactions = transactions.where((transaction) {
      return transaction.date.month == now.month &&
          transaction.date.year == now.year;
    }).toList();

    final totalIncome = currentMonthTransactions
        .where((transaction) => !transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final totalExpense = currentMonthTransactions
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final netIncome = totalIncome - totalExpense;

    var score = 50.0;

    if (totalIncome > 0) {
      final balanceRatio = netIncome / totalIncome;
      score += (balanceRatio * 20).clamp(-20.0, 20.0);
    } else if (totalExpense > 0) {
      score -= 10;
    }

    final savingRatio = totalIncome > 0 ? netIncome / totalIncome : 0.0;
    score += (savingRatio * 25).clamp(-15.0, 25.0);

    var budgetScore = 0.0;
    if (budgets.isNotEmpty) {
      var exceededCount = 0;
      for (final budget in budgets) {
        final spent = currentMonthTransactions
            .where(
              (transaction) =>
                  transaction.isExpense &&
                  transaction.category == budget.category,
            )
            .fold<double>(0, (sum, transaction) => sum + transaction.amount);

        if (budget.limit > 0 && spent > budget.limit) {
          exceededCount += 1;
        }
      }

      final respectedCount = budgets.length - exceededCount;
      budgetScore = (respectedCount / budgets.length) * 15 - exceededCount * 7;
      budgetScore = budgetScore.clamp(-20.0, 15.0);
    }
    score += budgetScore;

    var goalScore = 0.0;
    for (final goal in goals) {
      if (goal.targetAmount <= 0) continue;
      final progress = (goal.savedAmount / goal.targetAmount) * 100;
      if (progress >= 100) {
        goalScore += 8;
      } else if (progress >= 75) {
        goalScore += 5;
      } else if (progress >= 50) {
        goalScore += 2;
      }
    }
    score += goalScore.clamp(0.0, 20.0);

    final recentThreshold = now.subtract(const Duration(days: 7));
    final monthlyThreshold = now.subtract(const Duration(days: 30));
    final hasRecent7 = transactions.any(
      (transaction) => transaction.date.isAfter(recentThreshold),
    );
    final hasRecent30 = transactions.any(
      (transaction) => transaction.date.isAfter(monthlyThreshold),
    );

    if (hasRecent7) {
      score += 10;
    } else if (hasRecent30) {
      score -= 5;
    } else if (transactions.isNotEmpty) {
      score -= 15;
    } else {
      score -= 20;
    }

    final finalScore = score.clamp(0.0, 100.0).round();
    final level = _levelFromScore(finalScore);
    final description = _descriptionForLevel(level);

    return FinancialHealthResult(
      score: finalScore,
      level: level,
      description: description,
    );
  }

  static String _levelFromScore(int score) {
    if (score >= 80) return 'Excelente';
    if (score >= 60) return 'Bueno';
    if (score >= 40) return 'Necesita atención';
    return 'Crítico';
  }

  static String _descriptionForLevel(String level) {
    switch (level) {
      case 'Excelente':
        return 'Tus finanzas muestran hábitos saludables y un buen nivel de ahorro.';
      case 'Bueno':
        return 'Tu situación financiera es sólida, pero hay espacio para mejorar.';
      case 'Necesita atención':
        return 'Existen gastos elevados y oportunidades de mejora en tus presupuestos.';
      case 'Crítico':
        return 'Debes revisar tus gastos y tus hábitos de ahorro cuanto antes.';
      default:
        return 'Revisa tus finanzas para entender mejor tu salud financiera.';
    }
  }
}
