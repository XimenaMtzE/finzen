import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_layout.dart';
import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/category_service.dart';

import '../models/budget_model.dart';
import '../models/category_model.dart';

class AddBudgetScreen extends StatefulWidget {
  final BudgetModel? budget;
  final int? budgetKey;

  const AddBudgetScreen({super.key, this.budget, this.budgetKey});

  @override
  State<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends State<AddBudgetScreen> {
  final limitController = TextEditingController();

  String selectedCategory = CategoryService.general;

  @override
  void initState() {
    super.initState();

    if (widget.budget != null) {
      selectedCategory = widget.budget!.category;
      limitController.text = widget.budget!.limit.toStringAsFixed(2);
    }
  }

  Future<void> _createNewCategory() async {
    final currentUserId = AuthService.currentUser?.id;
    if (currentUserId == null) return;

    final nameController = TextEditingController();
    var selectedIcon = Icons.category;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nueva categoría'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      hintText: 'Nombre de categoría',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                          Icons.account_balance_wallet,
                          Icons.fastfood,
                          Icons.directions_car,
                          Icons.shopping_bag,
                          Icons.sports_esports,
                          Icons.local_hospital,
                          Icons.book,
                          Icons.coffee,
                        ].map((iconOption) {
                          final isSelected = iconOption == selectedIcon;
                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                selectedIcon = iconOption;
                              });
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                          .withValues(alpha: 0.18)
                                    : Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                iconOption,
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).iconTheme.color,
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final categoryName = nameController.text.trim();
                    if (categoryName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Ingresa un nombre para la nueva categoría',
                          ),
                        ),
                      );
                      return;
                    }

                    if (CategoryService.categoryExists(
                      categoryName,
                      currentUserId,
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'La categoría "$categoryName" ya existe.',
                          ),
                        ),
                      );
                      return;
                    }

                    final navigator = Navigator.of(dialogContext);
                    await CategoryService.createCustomCategory(
                      categoryName,
                      selectedIcon,
                      currentUserId,
                    );

                    if (!mounted) return;

                    setState(() {
                      selectedCategory = categoryName;
                    });

                    navigator.pop();
                  },
                  child: const Text('Crear'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void saveBudget() {
    final limit = double.tryParse(limitController.text.replaceAll(',', '.'));
    final currentUserId = AuthService.currentUser?.id;

    if (limit == null || limit <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa un monto válido')));
      return;
    }

    if (currentUserId == null) return;

    final box = Hive.box<BudgetModel>('budgets');
    final hasDuplicate = box.toMap().entries.any((entry) {
      final budget = entry.value;
      if (budget.userId != currentUserId) return false;
      if (widget.budgetKey != null && entry.key == widget.budgetKey) {
        return false;
      }
      return budget.category.toLowerCase() == selectedCategory.toLowerCase();
    });

    if (hasDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ya existe un presupuesto para $selectedCategory.'),
        ),
      );
      return;
    }

    final budget = BudgetModel(
      category: selectedCategory,
      limit: limit,
      userId: currentUserId,
    );

    if (widget.budget != null && widget.budgetKey != null) {
      box.put(widget.budgetKey!, budget);
    } else {
      box.add(budget);
    }

    Navigator.pop(context);
  }

  @override
  void dispose() {
    limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.budget != null ? 'Editar presupuesto' : 'Nuevo presupuesto',
        ),
      ),
      body: Padding(
        padding: AppLayout.pagePadding,
        child: Column(
          children: [
            ValueListenableBuilder(
              valueListenable: Hive.box<CategoryModel>(
                'categories',
              ).listenable(),
              builder: (context, Box<CategoryModel> box, _) {
                final currentUserId = AuthService.currentUser?.id;
                final categories = CategoryService.availableCategoryNames(
                  currentUserId,
                );

                if (!categories.contains(selectedCategory)) {
                  selectedCategory = categories.first;
                }

                return Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Icon(
                                CategoryService.getCategoryIcon(
                                  category,
                                  currentUserId,
                                ),
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Text(category),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value!;
                        });
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _createNewCategory,
                        icon: const Icon(Icons.add),
                        label: const Text('Crear nueva categoría'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: limitController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Límite mensual',
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: saveBudget,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text('Guardar presupuesto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
