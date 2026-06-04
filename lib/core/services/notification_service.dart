import 'package:flutter/foundation.dart';
// Notifications disabled temporarily due to Gradle compatibility issues
// Will be re-enabled in future versions with proper Android configuration

class NotificationService {
  static Future<void> init() async {}

  static Future<void> requestPermissions() async {}

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kDebugMode) {
      debugPrint('Notification (disabled): $title - $body');
    }
  }
}
