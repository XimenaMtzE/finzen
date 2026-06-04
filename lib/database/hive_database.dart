import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/settings_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class HiveDatabase {
  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(GoalModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(SettingsModelAdapter());
    Hive.registerAdapter(UserModelAdapter());

    // Try to open boxes with error recovery using a safe helper
    Future<void> openBoxSafe<T>(String name) async {
      try {
        await Hive.openBox<T>(name);
      } catch (e) {
        debugPrint('Error opening $name box: $e. Clearing...');
        try {
          await Hive.deleteBoxFromDisk(name);
        } catch (delErr) {
          debugPrint('Error deleting $name box: $delErr');
        }
        try {
          await Hive.openBox<T>(name);
        } catch (reopenErr) {
          debugPrint('Failed to open $name box after clearing: $reopenErr');
        }
      }
    }

    await openBoxSafe<TransactionModel>('transactions');
    await openBoxSafe<GoalModel>('goals');
    await openBoxSafe<BudgetModel>('budgets');
    await openBoxSafe<CategoryModel>('categories');
    await openBoxSafe<SettingsModel>('settings');
    await openBoxSafe<UserModel>('users');
    await openBoxSafe<dynamic>('session');
    await openBoxSafe<dynamic>('app');
  }
}
