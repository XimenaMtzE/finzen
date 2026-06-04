import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hive_flutter/hive_flutter.dart';

// theme-aware colors
import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/category_service.dart';
import '../models/transaction_model.dart';
import 'add_transaction_screen.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/empty_state.dart';

class MovementsScreen extends StatefulWidget {
  final bool showAppBar;

  const MovementsScreen({super.key, this.showAppBar = false});

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  String searchQuery = '';

  String selectedFilter = 'Todos';

  final List<String> filters = ['Todos', 'Ingresos', 'Gastos'];

  @override
  Widget build(BuildContext context) {
    final transactionBox = Hive.box<TransactionModel>('transactions');

    Widget wrapBody(Widget child) {
      if (!widget.showAppBar) return child;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Movimientos'),
        ),
        body: child,
      );
    }

    return ValueListenableBuilder(
      valueListenable: transactionBox.listenable(),

      builder: (context, Box<TransactionModel> box, _) {
        final currentUserId = AuthService.currentUser?.id;
        final transactionEntries = box
            .toMap()
            .entries
            .where((entry) => entry.value.userId == currentUserId)
            .toList()
            .reversed
            .toList();

        final currency = AuthService.currentUser?.currency ?? '\$';
        final visibleEntries = transactionEntries.where((entry) {
          final transaction = entry.value;
          final matchesSearch = transaction.title.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );

          bool matchesFilter = true;

          if (selectedFilter == 'Ingresos') {
            matchesFilter = !transaction.isExpense;
          } else if (selectedFilter == 'Gastos') {
            matchesFilter = transaction.isExpense;
          }

          return matchesSearch && matchesFilter;
        }).toList();

        if (visibleEntries.isEmpty) {
          return wrapBody(LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: EmptyState(
                    icon: Icons.receipt_long,
                    title: 'No hay movimientos',
                    subtitle:
                        'Comienza agregando tu primer ingreso o gasto para visualizar tu actividad financiera.',
                    onPressed: () {
                      NavigationHelper.push(context, const AddTransactionScreen());
                    },
                  ),
                ),
              );
            },
          ));
        }

        return wrapBody(
          Column(
            children: [
              AppPageContainer(
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar movimiento',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 45,
                      child: Wrap(
                        spacing: 12,
                        children: filters.map((filter) {
                          final isSelected = selectedFilter == filter;
                          return ChoiceChip(
                            label: Text(filter),
                            selected: isSelected,
                            selectedColor: Theme.of(context).colorScheme.primary,
                            backgroundColor: Theme.of(context).cardColor,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onSelected: (_) {
                              setState(() {
                                selectedFilter = filter;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                itemCount: visibleEntries.length,
                itemBuilder: (context, index) {
                  final entry = visibleEntries[index];
                  final transaction = entry.value;
                  final key = entry.key as int?;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Slidable(
                      endActionPane: ActionPane(
                        motion: const DrawerMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              NavigationHelper.push(
                                context,
                                AddTransactionScreen(
                                  transaction: transaction,
                                  transactionIndex: key,
                                ),
                              );
                            },
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.secondary,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onSecondary,
                            icon: Icons.edit,
                            borderRadius: BorderRadius.circular(20),
                          ),

                          SlidableAction(
                            onPressed: (_) {
                              box.delete(key);
                            },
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
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: CategoryService.getCategoryColor(
                                  context,
                                  transaction.category,
                                  currentUserId,
                                ).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                CategoryService.getCategoryIcon(
                                  transaction.category,
                                  currentUserId,
                                ),
                                color: CategoryService.getCategoryColor(
                                  context,
                                  transaction.category,
                                  currentUserId,
                                ),
                              ),
                            ),

                            const SizedBox(width: 16),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transaction.title,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    transaction.category,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color
                                          ?.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Icon(
                                  transaction.isExpense
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: transaction.isExpense
                                      ? Theme.of(context).colorScheme.error
                                      : Colors.green,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${transaction.isExpense ? '-' : '+'} $currency${transaction.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: transaction.isExpense
                                        ? Theme.of(context).colorScheme.error
                                        : Colors.green,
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
              ),
            ),
          ],
        ));
      },
    );
  }
}
