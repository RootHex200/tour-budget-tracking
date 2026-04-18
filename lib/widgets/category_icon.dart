import 'package:flutter/material.dart';

class CategoryIcon extends StatelessWidget {
  final String category;
  final Color color;
  final double size;

  const CategoryIcon({
    super.key,
    required this.category,
    required this.color,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      'Food'      => Icons.restaurant_rounded,
      'Transport' => Icons.directions_car_rounded,
      'Stay'      => Icons.house_rounded,
      'Activity'  => Icons.explore_rounded,
      _           => Icons.receipt_rounded,
    };
    return Icon(icon, color: color, size: size);
  }
}
