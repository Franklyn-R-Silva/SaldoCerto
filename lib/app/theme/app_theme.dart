// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:google_fonts/google_fonts.dart';

/// Central design tokens for SaldoCerto.
///
/// Palette follows a trustworthy fintech direction: a confident green as the
/// brand seed (positive balance) with semantic red for expenses. Typography is
/// IBM Plex Sans (finance / banking mood).
class AppColors {
  const AppColors._();

  static const Color seed = Color(0xFF1E8E5A); // brand green
  static const Color income = Color(0xFF1E8E5A); // positive / money in
  static const Color expense = Color(0xFFD64545); // money out
  static const Color warning = Color(0xFFE0A106); // near/over budget
}

/// 4dp spacing scale.
class AppSpacing {
  const AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Motion tokens. Product UI keeps transitions in the 150–250 ms band so the
/// interface stays responsive; motion conveys state, never decorates. Use these
/// instead of ad-hoc `Duration`s so timing stays consistent across screens.
class AppMotion {
  const AppMotion._();

  /// Micro-feedback (press, ripple, small toggles).
  static const Duration fast = Duration(milliseconds: 120);

  /// Default for most state transitions (switchers, reveals, number changes).
  static const Duration base = Duration(milliseconds: 200);

  /// Larger surfaces (sheets, section reveals). Ceiling for product motion.
  static const Duration slow = Duration(milliseconds: 260);

  /// Exponential ease-out — no bounce, no elastic (see impeccable motion rules).
  static const Curve standard = Curves.easeOutCubic;

  /// Slightly sharper ease-out for emphasized entrances.
  static const Curve emphasized = Curves.easeOutQuart;
}

/// Corner-radius scale, matching the values already used across the app so the
/// vocabulary is shared instead of hard-coded per widget.
class AppRadii {
  const AppRadii._();
  static const double sm = 12; // inputs, chips
  static const double md = 14; // buttons
  static const double lg = 16; // cards
  static const double xl = 20; // hero / balance card
  static const double sheet = 28; // bottom sheets
}

class AppTheme {
  const AppTheme._();

  static ThemeData light({Color? seed}) => _base(Brightness.light, seed);
  static ThemeData dark({Color? seed}) => _base(Brightness.dark, seed);

  static ThemeData _base(Brightness brightness, [Color? seed]) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed ?? AppColors.seed,
      brightness: brightness,
    );
    final baseText = brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: GoogleFonts.ibmPlexSansTextTheme(baseText),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: GoogleFonts.ibmPlexSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    );
  }
}
