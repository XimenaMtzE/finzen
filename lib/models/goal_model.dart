import 'package:hive/hive.dart';

part 'goal_model.g.dart';

@HiveType(typeId: 1)
class GoalModel {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final double targetAmount;

  @HiveField(2)
  final double savedAmount;

  @HiveField(3)
  final String userId;

  GoalModel({
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.userId,
  });
}
