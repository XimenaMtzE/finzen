import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/goal_projection_service.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/empty_state.dart';
import '../widgets/finzen_header.dart';
import 'add_goal_screen.dart';

class GoalsScreen extends StatelessWidget {
  final bool showHeader;

  const GoalsScreen({super.key, this.showHeader = true});

  @override
  Widget build(BuildContext context) {
    final goalsBox = Hive.box<GoalModel>('goals');
    final transactionsBox = Hive.box<TransactionModel>('transactions');
    final currentUserId = AuthService.currentUser?.id;
    final currency = AuthService.currentUser?.currency ?? '\$';

    final transactions = transactionsBox.values
        .where((t) => t.userId == currentUserId)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: AppPageContainer(
          child: Column(
            children: [
              if (showHeader) ...[
                FinzenHeader(title: 'Metas de ahorro', onMenuTap: () {}),
                SizedBox(height: AppSpacing.lg),
              ],

              Expanded(
                child: ValueListenableBuilder<Box<GoalModel>>(
                  valueListenable: goalsBox.listenable(),
                  builder: (context, box, _) {
                    final entries = box
                        .toMap()
                        .entries
                        .where((entry) => entry.value.userId == currentUserId)
                        .toList()
                        .reversed
                        .toList();

                    final goals = entries.map((entry) => entry.value).toList();

                    final projections =
                        GoalProjectionService.generateProjections(
                          goals: goals,
                          transactions: transactions,
                        );

                    if (goals.isEmpty) {
                      return EmptyState(
                        icon: Icons.flag,
                        title: 'No hay metas aún',
                        subtitle:
                            'Agrega tu primera meta de ahorro para empezar a construir tus objetivos financieros.',
                        onPressed: () {
                          NavigationHelper.push(context, const AddGoalScreen());
                        },
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final progress = goal.targetAmount == 0
                            ? 0.0
                            : (goal.savedAmount / goal.targetAmount).clamp(
                                0.0,
                                1.0,
                              );
                        final percentage = (progress * 100).toStringAsFixed(0);
                        final entry = entries[index];
                        final key = entry.key;

                        final projection = projections.firstWhere(
                          (p) => p.goalName == goal.title,
                          orElse: () => GoalProjectionResult(
                            goalName: goal.title,
                            targetAmount: goal.targetAmount,
                            currentAmount: goal.savedAmount,
                            remainingAmount:
                                (goal.targetAmount - goal.savedAmount).clamp(
                                  0.0,
                                  double.infinity,
                                ),
                            estimatedMonths: 0,
                            message:
                                'No existen datos suficientes para realizar una proyección.',
                          ),
                        );

                        return Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.lg),
                          child: Slidable(
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) {
                                    NavigationHelper.push(
                                      context,
                                      AddGoalScreen(goal: goal, goalKey: key),
                                    );
                                  },
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  icon: Icons.edit,
                                  label: 'Editar',
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                SlidableAction(
                                  onPressed: (_) => box.delete(key),
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.error,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onError,
                                  icon: Icons.delete,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ],
                            ),
                            child: Container(
                              padding: EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          goal.title,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text('$percentage%'),
                                    ],
                                  ),
                                  SizedBox(height: AppSpacing.lg),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 14,
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.06),
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.lg),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Ahorrado: $currency${goal.savedAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                      Text(
                                        'Meta: $currency${goal.targetAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: AppSpacing.md),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Faltante: $currency${(projection.remainingAmount).toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                      Text(
                                        projection.estimatedMonths > 0
                                            ? '${projection.estimatedMonths} meses'
                                            : 'N/A',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: AppSpacing.sm),
                                  Text(
                                    projection.message,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.color,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {
                                            NavigationHelper.push(
                                              context,
                                              AddGoalScreen(
                                                goal: goal,
                                                goalKey: key,
                                              ),
                                            );
                                          },
                                          icon: Icon(
                                            Icons.edit,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                          label: const Text('Editar'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                            side: BorderSide(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {
                                            box.delete(key);
                                          },
                                          icon: Icon(
                                            Icons.delete,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                          ),
                                          label: const Text('Eliminar'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                            side: BorderSide(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.error,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ValueListenableBuilder<Box<GoalModel>>(
        valueListenable: goalsBox.listenable(),
        builder: (context, box, _) {
          final hasGoals = box.values
              .where((goal) => goal.userId == currentUserId)
              .isNotEmpty;

          if (!hasGoals) return const SizedBox.shrink();

          return FloatingActionButton(
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Icon(
              Icons.add,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            onPressed: () {
              NavigationHelper.push(context, const AddGoalScreen());
            },
          );
        },
      ),
    );
  }
}
