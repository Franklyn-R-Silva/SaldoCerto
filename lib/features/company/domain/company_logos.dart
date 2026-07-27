// Flutter imports:
import 'package:flutter/material.dart';

/// The ten built-in company logos the user can pick instead of uploading a
/// photo. Each one is an icon + a brand colour, drawn by `CompanyAvatar` as a
/// gradient badge — there is no binary asset, so a preset works offline, stays
/// crisp at any radius and follows the app theme.
///
/// Persisted as a stable STRING KEY (`companies.logo_icon`), never as an
/// `IconData` codepoint — same rule as `CategoryIcons` (see CLAUDE.md).
class CompanyLogos {
  const CompanyLogos._();

  /// Key -> icon. Adding an entry is safe; renaming/removing one is not, since
  /// existing rows store the key (unknown keys fall back via [resolve]).
  static const Map<String, IconData> all = {
    'store': Icons.storefront_rounded,
    'factory': Icons.factory_rounded,
    'agro': Icons.agriculture_rounded,
    'tech': Icons.memory_rounded,
    'food': Icons.restaurant_rounded,
    'health': Icons.local_hospital_rounded,
    'build': Icons.construction_rounded,
    'transport': Icons.local_shipping_rounded,
    'finance': Icons.account_balance_rounded,
    'services': Icons.handyman_rounded,
  };

  /// The colour each preset is shown in by default (ARGB, as stored in
  /// `companies.logo_color`). Drawn from the same family as
  /// `CategoryIcons.palette` so the company badge sits in the app's palette.
  static const Map<String, int> colors = {
    'store': 0xFF1E8E5A, // green
    'factory': 0xFF2563EB, // blue
    'agro': 0xFF65A30D, // lime
    'tech': 0xFF7C3AED, // purple
    'food': 0xFFD64545, // red
    'health': 0xFF0891B2, // cyan
    'build': 0xFFE0A106, // amber
    'transport': 0xFF4B5563, // slate
    'finance': 0xFF1D4ED8, // indigo
    'services': 0xFFDB2777, // pink
  };

  /// The keys in display order (the picker renders them in this order).
  static List<String> get keys => all.keys.toList(growable: false);

  /// The icon for [key], falling back to a neutral business badge so a row
  /// written by a newer app version never renders as a blank.
  static IconData resolve(String? key) =>
      all[key] ?? Icons.business_center_rounded;

  /// The default colour for [key], falling back to the first palette entry.
  static int colorOf(String? key) => colors[key] ?? 0xFF1E8E5A;
}
