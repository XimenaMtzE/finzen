import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/category_model.dart';

class CategoryService {
  static const general = 'General';

  static const List<Map<String, dynamic>> _defaultCategories = [
    {
      'name': general,
      'icon': Icons.account_balance_wallet,
      'color': Colors.blueGrey,
    },
    {'name': 'Comida', 'icon': Icons.fastfood, 'color': Colors.orange},
    {'name': 'Transporte', 'icon': Icons.directions_car, 'color': Colors.blue},
    {'name': 'Compras', 'icon': Icons.shopping_bag, 'color': Colors.purple},
    {
      'name': 'Entretenimiento',
      'icon': Icons.sports_esports,
      'color': Colors.red,
    },
    {'name': 'Salud', 'icon': Icons.local_hospital, 'color': Colors.green},
    {'name': 'Educación', 'icon': Icons.book, 'color': Colors.teal},
  ];

  static final Map<int, IconData> _customIconMap = {
    Icons.account_balance_wallet.codePoint: Icons.account_balance_wallet,
    Icons.fastfood.codePoint: Icons.fastfood,
    Icons.directions_car.codePoint: Icons.directions_car,
    Icons.shopping_bag.codePoint: Icons.shopping_bag,
    Icons.sports_esports.codePoint: Icons.sports_esports,
    Icons.local_hospital.codePoint: Icons.local_hospital,
    Icons.book.codePoint: Icons.book,
    Icons.coffee.codePoint: Icons.coffee,
    Icons.category.codePoint: Icons.category,
  };

  static List<String> get defaultCategoryNames =>
      _defaultCategories.map((item) => item['name'] as String).toList();

  static List<CategoryModel> customCategories(String? userId) {
    final box = Hive.box<CategoryModel>('categories');
    return box.values.where((category) => category.userId == userId).toList();
  }

  static List<String> availableCategoryNames(String? userId) {
    final customCategoryNames = customCategories(userId)
        .map((category) => category.name)
        .where(
          (name) => !defaultCategoryNames
              .map((defaultName) => defaultName.toLowerCase())
              .contains(name.toLowerCase()),
        )
        .toList();

    return [...defaultCategoryNames, ...customCategoryNames];
  }

  static bool categoryExists(String name, String? userId) {
    return availableCategoryNames(
      userId,
    ).any((category) => category.toLowerCase() == name.toLowerCase());
  }

  static CategoryModel? findCustomCategory(String name, String? userId) {
    for (final category in customCategories(userId)) {
      if (category.name.toLowerCase() == name.toLowerCase()) {
        return category;
      }
    }
    return null;
  }

  static IconData getCategoryIcon(String categoryName, String? userId) {
    final customCategory = findCustomCategory(categoryName, userId);
    if (customCategory != null) {
      return _customIconMap[customCategory.iconCodePoint] ??
          Icons.account_balance_wallet;
    }

    final defaultCategory = _defaultCategories.firstWhere(
      (item) =>
          (item['name'] as String).toLowerCase() == categoryName.toLowerCase(),
      orElse: () => {},
    );

    return defaultCategory.isNotEmpty
        ? defaultCategory['icon'] as IconData
        : Icons.account_balance_wallet;
  }

  static Color getCategoryColor(
    BuildContext context,
    String categoryName,
    String? userId,
  ) {
    final defaultCategory = _defaultCategories.firstWhere(
      (item) =>
          (item['name'] as String).toLowerCase() == categoryName.toLowerCase(),
      orElse: () => {},
    );

    if (defaultCategory.isNotEmpty) {
      return defaultCategory['color'] as Color;
    }

    return Theme.of(context).colorScheme.primary;
  }

  static Future<CategoryModel?> createCustomCategory(
    String name,
    IconData icon,
    String userId,
  ) async {
    final box = Hive.box<CategoryModel>('categories');
    final category = CategoryModel(
      name: name,
      iconCodePoint: icon.codePoint,
      iconFontFamily: icon.fontFamily ?? 'MaterialIcons',
      userId: userId,
    );

    await box.add(category);
    return category;
  }
}
