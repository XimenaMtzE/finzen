import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 5)
class CategoryModel {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int iconCodePoint;

  @HiveField(2)
  final String iconFontFamily;

  @HiveField(3)
  final String userId;

  CategoryModel({
    required this.name,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.userId,
  });
}
