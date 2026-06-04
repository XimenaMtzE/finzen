import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// theme-aware colors
import '../core/services/auth_service.dart';
import '../core/services/category_service.dart';
import '../core/layout/responsive.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';

import 'add_budget_screen.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/empty_state.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = AuthService.currentUser?.id;
    final budgetsBox = Hive.box<BudgetModel>('budgets');
    final transactionsBox = Hive.box<TransactionModel>('transactions');

    return ValueListenableBuilder(
      valueListenable: budgetsBox.listenable(),
      builder: (context, Box<BudgetModel> box, _) {
        final budgetEntries = box
            .toMap()
            .entries
            .where((entry) => entry.value.userId == currentUserId)
            .toList();

        if (budgetEntries.isEmpty) {
            return EmptyState(
            icon: Icons.account_balance_wallet,
            title: 'Sin presupuestos',
            subtitle:
                'Define límites mensuales para controlar mejor tus gastos.',
            onPressed: () {
              NavigationHelper.push(context, const AddBudgetScreen());
            },
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          itemCount: budgetEntries.length,
          itemBuilder: (context, index) {
            final entry = budgetEntries[index];
            final budget = entry.value;
            final budgetKey = entry.key as int;
            double spent = 0;

            for (var transaction in transactionsBox.values) {
              if (transaction.userId != currentUserId) continue;
              if (transaction.category == budget.category &&
                  transaction.isExpense) {
                spent += transaction.amount;
              }
            }

            final progress = budget.limit > 0 ? spent / budget.limit : 0.0;
            final progressValue = progress.clamp(0.0, 1.0);

            return Container(
              margin: EdgeInsets.only(bottom: AppSpacing.lg),
              padding: EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: CategoryService.getCategoryColor(
                            context,
                            budget.category,
                            currentUserId,
                          ).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          CategoryService.getCategoryIcon(
                            budget.category,
                            currentUserId,
                          ),
                          color: CategoryService.getCategoryColor(
                            context,
                            budget.category,
                            currentUserId,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          budget.category,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          NavigationHelper.push(
                            context,
                            AddBudgetScreen(
                              budget: budget,
                              budgetKey: budgetKey,
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                        color: Theme.of(context).colorScheme.primary,
                        tooltip: 'Editar presupuesto',
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () async {
                          final confirmed =
                              await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) {
                                  return AlertDialog(
                                    title: const Text('Eliminar presupuesto'),
                                    content: const Text(
                                      '¿Seguro que deseas eliminar este presupuesto?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext, false);
                                        },
                                        child: const Text('Cancelar'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext, true);
                                        },
                                        child: const Text('Eliminar'),
                                      ),
                                    ],
                                  );
                                },
                              ) ??
                              false;

                          if (confirmed) {
                            box.delete(budgetKey);
                          }
                        },
                        icon: const Icon(Icons.delete),
                        color: Theme.of(context).colorScheme.error,
                        tooltip: 'Eliminar presupuesto',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 14,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.06),
                      color: progress >= 1
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AuthService.currentUser?.currency ?? '\$'}${spent.toStringAsFixed(2)}",
                      ),
                      Text(
                        "${AuthService.currentUser?.currency ?? '\$'}${budget.limit.toStringAsFixed(2)}",
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
