import '../../models/goal_model.dart';
import '../../models/transaction_model.dart';

class GoalProjectionResult {
  final String goalName;
  final double targetAmount;
  final double currentAmount;
  final double remainingAmount;
  final int estimatedMonths;
  final String message;

  GoalProjectionResult({
    required this.goalName,
    required this.targetAmount,
    required this.currentAmount,
    required this.remainingAmount,
    required this.estimatedMonths,
    required this.message,
  });

  double get completionPercent {
    if (targetAmount <= 0) return 0.0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  bool get isCompleted => remainingAmount <= 0;
}

class GoalProjectionService {
  static List<GoalProjectionResult> generateProjections({
    required List<GoalModel> goals,
    required List<TransactionModel> transactions,
  }) {
    final averageMonthlySavings = _calculateAverageMonthlySavings(transactions);

    return goals.map((goal) {
      final remaining = (goal.targetAmount - goal.savedAmount).clamp(
        0.0,
        double.infinity,
      );

      if (remaining <= 0) {
        return GoalProjectionResult(
          goalName: goal.title,
          targetAmount: goal.targetAmount,
          currentAmount: goal.savedAmount,
          remainingAmount: 0,
          estimatedMonths: 0,
          message: 'Meta completada',
        );
      }

      if (averageMonthlySavings <= 0) {
        return GoalProjectionResult(
          goalName: goal.title,
          targetAmount: goal.targetAmount,
          currentAmount: goal.savedAmount,
          remainingAmount: remaining,
          estimatedMonths: 0,
          message: 'No existen datos suficientes para realizar una proyección.',
        );
      }

      final months = (remaining / averageMonthlySavings).ceil();
      final timeframe = months == 1 ? '1 mes' : '$months meses';

      return GoalProjectionResult(
        goalName: goal.title,
        targetAmount: goal.targetAmount,
        currentAmount: goal.savedAmount,
        remainingAmount: remaining,
        estimatedMonths: months,
        message:
            'Al ritmo actual alcanzarás esta meta en aproximadamente $timeframe.',
      );
    }).toList();
  }

  static double _calculateAverageMonthlySavings(
    List<TransactionModel> transactions,
  ) {
    final savingsTransactions = transactions
        .where((transaction) => !transaction.isExpense)
        .toList();
    if (savingsTransactions.isEmpty) {
      return 0.0;
    }

    final totalSavings = savingsTransactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.amount,
    );
    final firstDate = savingsTransactions
        .map((transaction) => transaction.date)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final lastDate = savingsTransactions
        .map((transaction) => transaction.date)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final months = _monthsBetween(firstDate, lastDate);

    return months > 0 ? totalSavings / months : totalSavings;
  }

  static int _monthsBetween(DateTime start, DateTime end) {
    final months = (end.year - start.year) * 12 + end.month - start.month + 1;
    return months < 1 ? 1 : months;
  }

  static GoalProjectionResult? findNearestCompletion(
    List<GoalProjectionResult> projections,
  ) {
    if (projections.isEmpty) return null;

    final sortedProjections = projections.toList()
      ..sort((a, b) => b.completionPercent.compareTo(a.completionPercent));

    return sortedProjections.first;
  }
}
