import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 2)
class BudgetModel {
  @HiveField(0)
  final String category;

  @HiveField(1)
  final double limit;

  @HiveField(2)
  final String userId;

  BudgetModel({
    required this.category,
    required this.limit,
    required this.userId,
  });
}
