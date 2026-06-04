import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/settings_model.dart';
import '../../models/user_model.dart';
import 'auth_service.dart';

class SettingsService {
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(
    ThemeMode.light,
  );

  static final ValueNotifier<String> userNameNotifier = ValueNotifier('Ximena');

  static final ValueNotifier<String> currencyNotifier = ValueNotifier('\$');
  static final ValueNotifier<bool> notificationsEnabledNotifier = ValueNotifier(
    true,
  );

  static Future<void> init() async {
    // Init is called before auth, so we just set defaults
    // Settings will be loaded per-user in syncFromAuth
    themeNotifier.value = ThemeMode.light;
    userNameNotifier.value = 'User';
    currencyNotifier.value = '\$';
    notificationsEnabledNotifier.value = true;
  }

  static Future<void> syncFromAuth(UserModel? user) async {
    final box = Hive.box<SettingsModel>('settings');

    if (user == null) {
      // User logged out - reset to defaults
      themeNotifier.value = ThemeMode.light;
      userNameNotifier.value = 'User';
      currencyNotifier.value = '\$';
      notificationsEnabledNotifier.value = true;
      return;
    }

    // Load or create user-specific settings using userId as key
    final existingSettings = box.get(user.id);

    final settings =
        existingSettings ??
        SettingsModel(
          isDarkMode: false,
          userName: user.name,
          currency: user.currency,
          userId: user.id,
          notificationsEnabled: true,
        );

    // Save user-specific settings
    await box.put(user.id, settings);

    // Update notifiers
    themeNotifier.value = settings.isDarkMode
        ? ThemeMode.dark
        : ThemeMode.light;
    userNameNotifier.value = settings.userName;
    currencyNotifier.value = settings.currency;
    notificationsEnabledNotifier.value = settings.notificationsEnabled;
  }

  static Future<void> saveSettings({
    required bool isDarkMode,
    bool notificationsEnabled = true,
  }) async {
    final box = Hive.box<SettingsModel>('settings');
    final currentUser = AuthService.currentUser;

    if (currentUser == null) return;

    final existing = box.get(currentUser.id);

    final settings = SettingsModel(
      isDarkMode: isDarkMode,
      userName: existing?.userName ?? userNameNotifier.value,
      currency: existing?.currency ?? currencyNotifier.value,
      userId: currentUser.id,
      notificationsEnabled: notificationsEnabled,
    );

    await box.put(currentUser.id, settings);

    themeNotifier.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    userNameNotifier.value = settings.userName;
    currencyNotifier.value = settings.currency;
    notificationsEnabledNotifier.value = notificationsEnabled;
  }

  // Helper to get current user's settings
  static SettingsModel? getCurrentUserSettings() {
    final box = Hive.box<SettingsModel>('settings');
    final currentUser = AuthService.currentUser;
    if (currentUser == null) return null;
    return box.get(currentUser.id);
  }
}
