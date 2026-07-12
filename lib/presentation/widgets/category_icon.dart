import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/transaction_entry.dart';

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({required this.category, super.key, this.size = 46});

  final TransactionCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category.index);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(size * .35),
      ),
      child: Icon(
        categoryMaterialIcon(category),
        color: color,
        size: size * .48,
      ),
    );
  }
}

IconData categoryMaterialIcon(TransactionCategory category) =>
    switch (category) {
      TransactionCategory.food => Icons.restaurant_rounded,
      TransactionCategory.shopping => Icons.shopping_bag_rounded,
      TransactionCategory.transport => Icons.directions_car_rounded,
      TransactionCategory.bills => Icons.receipt_long_rounded,
      TransactionCategory.salary => Icons.work_rounded,
      TransactionCategory.transfer => Icons.swap_horiz_rounded,
      TransactionCategory.other => Icons.category_rounded,
    };
