import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

// theme-aware colors
import '../core/constants/app_layout.dart';
import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/category_service.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;
  final int? transactionIndex;
  final bool initialIsExpense;

  const AddTransactionScreen({
    super.key,
    this.transaction,
    this.transactionIndex,
    this.initialIsExpense = true,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  bool isExpense = true;
  DateTime selectedDate = DateTime.now();
  String selectedCategory = CategoryService.general;

  @override
  void initState() {
    super.initState();

    if (widget.transaction != null) {
      final transaction = widget.transaction!;
      titleController.text = transaction.title;
      amountController.text = transaction.amount.toString();
      selectedCategory = transaction.category;
      selectedDate = transaction.date;
      isExpense = transaction.isExpense;
    } else {
      isExpense = widget.initialIsExpense;
    }
  }

  Future<void> pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      locale: const Locale('es', 'ES'),
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  void saveTransaction() {
    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.replaceAll(',', '.'));

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Completa todos los campos correctamente con un monto válido',
          ),
        ),
      );

      return;
    }

    final transaction = TransactionModel(
      title: title,
      amount: amount,
      category: selectedCategory,
      date: selectedDate,
      isExpense: isExpense,
      userId: widget.transaction?.userId ?? AuthService.currentUser?.id ?? '',
    );

    final box = Hive.box<TransactionModel>('transactions');

    if (widget.transaction != null) {
      box.put(widget.transactionIndex, transaction);
    } else {
      box.add(transaction);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.transaction != null
              ? 'Movimiento actualizado'
              : 'Movimiento guardado',
        ),
      ),
    );

    Navigator.pop(context);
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

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction != null ? 'Editar movimiento' : 'Nuevo movimiento',
        ),
      ),

      body: SingleChildScrollView(
        padding: AppLayout.pagePadding,

        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpense = true;
                      });
                    },

                    child: Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: isExpense
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).cardColor,

                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Center(
                        child: Text(
                          'Gasto',

                          style: TextStyle(
                            color: isExpense
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpense = false;
                      });
                    },

                    child: Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: !isExpense
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).cardColor,

                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Center(
                        child: Text(
                          'Ingreso',

                          style: TextStyle(
                            color: !isExpense
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: AppSpacing.xl),

            TextField(
              controller: titleController,

              decoration: InputDecoration(
                hintText: 'Título',

                filled: true,
                fillColor: Theme.of(context).cardColor,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),

                  borderSide: BorderSide.none,
                ),
              ),
            ),

            SizedBox(height: AppSpacing.md),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Monto',

                filled: true,
                fillColor: Theme.of(context).cardColor,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),

                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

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
                        return DropdownMenuItem<String>(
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

            GestureDetector(
              onTap: pickDate,

              child: Container(
                width: double.infinity,

                padding: EdgeInsets.all(AppSpacing.md),

                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: Theme.of(context).iconTheme.color,
                    ),

                    const SizedBox(width: 12),

                    Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 60,

              child: ElevatedButton(
                onPressed: saveTransaction,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,

                  foregroundColor: Theme.of(context).colorScheme.onPrimary,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                child: const Text(
                  'Guardar movimiento',

                  style: TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
