import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../screens/add_transaction_screen.dart';
import '../screens/goals_screen.dart';
import '../screens/movements_screen.dart';
import '../widgets/action_button.dart';
import '../widgets/balance_card_live.dart';
import '../widgets/financial_health_card.dart';
import '../widgets/goal_projection_card.dart';
import '../widgets/financial_alert_card.dart';
import '../core/constants/app_layout.dart';
import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/financial_alerts_service.dart';
import '../core/services/financial_health_service.dart';
import '../core/services/financial_insights_service.dart';
import '../core/services/goal_projection_service.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/insight_card.dart';
import '../widgets/mini_chart.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/onboarding_tooltip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionBox = Hive.box<TransactionModel>('transactions');

    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: transactionBox.listenable(),

        builder: (context, Box<TransactionModel> box, _) {
          final currentUserId = AuthService.currentUser?.id;
          final currency = AuthService.currentUser?.currency ?? '\$';
          final transactions = box.values
              .where((transaction) => transaction.userId == currentUserId)
              .toList()
              .reversed
              .toList();

          double totalIncome = 0;
          double totalExpense = 0;

          for (var transaction in transactions) {
            if (transaction.isExpense) {
              totalExpense += transaction.amount;
            } else {
              totalIncome += transaction.amount;
            }
          }

          final budgetBox = Hive.box<BudgetModel>('budgets');
          final goalsBox = Hive.box<GoalModel>('goals');
          final budgets = budgetBox.values
              .where((budget) => budget.userId == currentUserId)
              .toList();
          final goals = goalsBox.values
              .where((goal) => goal.userId == currentUserId)
              .toList();
          final insights = FinancialInsightsService.generateInsights(
            transactions: transactions,
            budgets: budgets,
            goals: goals,
          );
          final financialHealth = FinancialHealthService.evaluate(
            transactions: transactions,
            budgets: budgets,
            goals: goals,
          );
          final alerts = FinancialAlertsService.generateAlerts(
            transactions: transactions,
            budgets: budgets,
            goals: goals,
          );
          final projections = GoalProjectionService.generateProjections(
            goals: goals,
            transactions: transactions,
          );
          final closestGoalProjection =
              GoalProjectionService.findNearestCompletion(projections);

          return SingleChildScrollView(
            child: AppPageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BalanceCardLive(),
                  SizedBox(height: AppSpacing.lg),
                  const OnboardingWalkthrough(),
                  SizedBox(height: AppLayout.smallSpacing),

                  SizedBox(height: AppLayout.sectionSpacing),
                  FinancialHealthCard(result: financialHealth),
                  const SizedBox(height: AppLayout.sectionSpacing),
                  const Text(
                    'Alertas Financieras',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppLayout.smallSpacing),
                  if (alerts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(
                          AppLayout.cardRadius,
                        ),
                      ),
                      child: const Text(
                        'No hay alertas activas en este momento.',
                        style: TextStyle(fontSize: 14),
                      ),
                    )
                  else
                    Column(
                      children: alerts
                          .take(3)
                          .map((alert) => FinancialAlertCard(alert: alert))
                          .toList(),
                    ),
                  SizedBox(height: AppLayout.sectionSpacing),
                  const Text(
                    'Proyección de Metas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppLayout.smallSpacing),
                  if (closestGoalProjection == null)
                    Container(
                      width: double.infinity,
                      padding: AppLayout.cardPadding,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(
                          AppLayout.cardRadius,
                        ),
                      ),
                      child: const Text(
                        'Agrega metas e ingresos para ver una proyección de tiempo.',
                        style: TextStyle(fontSize: 14),
                      ),
                    )
                  else
                    GoalProjectionCard(
                      projection: closestGoalProjection,
                      currencySymbol: currency,
                    ),
                  const SizedBox(height: AppLayout.sectionSpacing),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: MiniChart(
                        income: totalIncome,
                        expense: totalExpense,
                      ),
                    ),
                  ),

                  SizedBox(height: AppSpacing.lg),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Análisis inteligente',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (insights.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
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
                                  .map(
                                    (insight) => InsightCard(insight: insight),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppLayout.sectionSpacing),

                  Row(
                    children: [
                      ActionButton(
                        icon: Icons.remove,
                        label: 'Gasto',
                        onTap: () {
                          NavigationHelper.push(
                            context,
                            const AddTransactionScreen(initialIsExpense: true),
                          );
                        },
                      ),

                      const SizedBox(width: 16),

                      ActionButton(
                        icon: Icons.add,
                        label: 'Ingreso',
                        onTap: () {
                          NavigationHelper.push(
                            context,
                            const AddTransactionScreen(initialIsExpense: false),
                          );
                        },
                      ),

                      const SizedBox(width: 16),

                      ActionButton(
                        icon: Icons.flag,
                        label: 'Meta',
                        onTap: () {
                          NavigationHelper.push(context, const GoalsScreen());
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.xl),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      const Text(
                        'Movimientos recientes',

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          NavigationHelper.push(
                            context,
                            const MovementsScreen(showAppBar: true),
                          );
                        },

                        child: const Text('Ver todos'),
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.md),

                  if (transactions.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),

                        child: Text('No hay movimientos aún'),
                      ),
                    )
                  else
                    ...transactions.take(5).map((transaction) {
                      return TransactionTile(
                        title: transaction.title,
                        date: DateFormat('dd/MM/yyyy').format(transaction.date),
                        amount:
                            '${transaction.isExpense ? '-' : '+'} $currency${transaction.amount.toStringAsFixed(2)}',
                        isExpense: transaction.isExpense,
                        category: transaction.category,
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
