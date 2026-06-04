import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 3)
class SettingsModel {
  @HiveField(0)
  final bool isDarkMode;

  @HiveField(1)
  final String userName;

  @HiveField(2)
  final String currency;

  @HiveField(3)
  final bool notificationsEnabled;

  @HiveField(4)
  final String userId;

  SettingsModel({
    required this.isDarkMode,
    required this.userName,
    required this.currency,
    required this.userId,
    this.notificationsEnabled = true,
  });
}
