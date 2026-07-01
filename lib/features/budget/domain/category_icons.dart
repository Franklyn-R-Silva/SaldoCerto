// Flutter imports:
import 'package:flutter/material.dart';

/// Stable string keys -> Material icons. Storing the key (not the codepoint)
/// keeps the DB portable and avoids tree-shaking issues with dynamic IconData.
class CategoryIcons {
  const CategoryIcons._();

  static const Map<String, IconData> all = {
    'home': Icons.home_outlined,
    'food': Icons.restaurant_outlined,
    'transport': Icons.directions_car_outlined,
    'health': Icons.favorite_outline,
    'education': Icons.school_outlined,
    'shopping': Icons.shopping_bag_outlined,
    'entertainment': Icons.movie_outlined,
    'bills': Icons.receipt_long_outlined,
    'savings': Icons.savings_outlined,
    'pets': Icons.pets_outlined,
    'travel': Icons.flight_outlined,
    'category': Icons.category_outlined,
  };

  static IconData resolve(String key) =>
      all[key] ?? Icons.category_outlined;

  /// Suggested palette for new categories (from the app color scheme family).
  static const List<int> palette = [
    0xFF1E8E5A, // green
    0xFF2563EB, // blue
    0xFFD64545, // red
    0xFFE0A106, // amber
    0xFF7C3AED, // purple
    0xFF0891B2, // cyan
    0xFFDB2777, // pink
    0xFF4B5563, // slate
  ];
}
