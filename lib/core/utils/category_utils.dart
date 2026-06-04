import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/category_service.dart';

class CategoryUtils {
  static IconData getCategoryIcon(String category) {
    return CategoryService.getCategoryIcon(
      category,
      AuthService.currentUser?.id,
    );
  }

  static Color getCategoryColor(BuildContext context, String category) {
    return CategoryService.getCategoryColor(
      context,
      category,
      AuthService.currentUser?.id,
    );
  }
}
