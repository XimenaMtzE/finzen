import 'package:flutter/material.dart';

import 'core/services/auth_service.dart';
import 'core/services/settings_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'database/hive_database.dart';

import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveDatabase.init();
  await AuthService.init();
  await SettingsService.init();
  await NotificationService.init();
  await NotificationService.requestPermissions();

  runApp(const FinZenApp());
}

class FinZenApp extends StatelessWidget {
  const FinZenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: SettingsService.themeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FinZen',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
