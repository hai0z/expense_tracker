import 'package:flutter/material.dart';
import '../../../core/constants/app_icons.dart';
import '../../../domain/entities/category.dart';

class CategoryIcon extends StatelessWidget {
  final Category category;
  final double size;
  final bool showBackground;

  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 40,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final icon =
        AppIcons.categoryIcons[category.icon] ?? Icons.category_rounded;

    if (!showBackground) {
      return Icon(icon, size: size * 0.6, color: category.color);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: category.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.5, color: category.color),
    );
  }
}
