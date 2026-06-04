import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_layout.dart';
import '../core/layout/responsive.dart';
// theme-aware colors
import '../core/services/auth_service.dart';

import '../models/goal_model.dart';

class AddGoalScreen extends StatefulWidget {
  final GoalModel? goal;
  final dynamic goalKey;

  const AddGoalScreen({super.key, this.goal, this.goalKey});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final titleController = TextEditingController();
  final targetController = TextEditingController();
  final savedController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.goal != null) {
      titleController.text = widget.goal!.title;
      targetController.text = widget.goal!.targetAmount.toString();
      savedController.text = widget.goal!.savedAmount.toString();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    targetController.dispose();
    savedController.dispose();
    super.dispose();
  }

  void saveGoal() {
    final title = titleController.text.trim();
    final target = double.tryParse(targetController.text);
    final saved =
        double.tryParse(savedController.text.replaceAll(',', '.')) ?? 0;

    if (title.isEmpty || target == null || target <= 0 || saved < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor completa el nombre, monto objetivo y monto ahorrado correctamente',
          ),
        ),
      );
      return;
    }

    final goal = GoalModel(
      title: title,
      targetAmount: target,
      savedAmount: saved,
      userId: widget.goal?.userId ?? AuthService.currentUser?.id ?? '',
    );

    final box = Hive.box<GoalModel>('goals');

    if (widget.goal != null && widget.goalKey != null) {
      box.put(widget.goalKey, goal);
    } else {
      box.add(goal);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.goal != null
              ? 'Meta actualizada correctamente'
              : 'Meta guardada correctamente',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goal != null ? 'Editar meta' : 'Nueva meta'),
      ),
      body: SingleChildScrollView(
        padding: AppLayout.pagePadding,
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Nombre de la meta',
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
              controller: targetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Monto objetivo',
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
              controller: savedController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Monto ahorrado',
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: saveGoal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  widget.goal != null ? 'Actualizar meta' : 'Guardar meta',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
