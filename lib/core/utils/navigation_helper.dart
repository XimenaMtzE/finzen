import 'package:flutter/material.dart';
import 'page_transition.dart';

class NavigationHelper {
  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      PageTransitionAnimation.createRoute(page) as Route<T>,
    );
  }

  static Future<T?> pushReplacement<T>(BuildContext context, Widget page) {
    return Navigator.pushReplacement<T, T>(
      context,
      PageTransitionAnimation.createRoute(page) as Route<T>,
    );
  }

  static Future<T?> pushAndRemoveUntil<T>(BuildContext context, Widget page) {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      PageTransitionAnimation.createRoute(page) as Route<T>,
      (route) => false,
    );
  }
}
