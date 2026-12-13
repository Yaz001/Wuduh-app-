import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

abstract final class AppColors {
  static const ink = Color(0xFF10262F);
  static const inkSoft = Color(0xFF26434B);
  static const mint = Color(0xFF58D6B2);
  static const mintDark = Color(0xFF1DAA87);
  static const mintPale = Color(0xFFE4F8F1);
  static const cream = Color(0xFFF7F5EF);
  static const paper = Color(0xFFFFFEFB);
  static const coral = Color(0xFFFF8E78);
  static const gold = Color(0xFFF5BF55);
  static const sky = Color(0xFF76B9E8);
  static const lilac = Color(0xFF9A91E8);
  static const muted = Color(0xFF596B73);
  static const border = Color(0xFFE8EBE7);
}

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.mintDark,
    brightness: Brightness.light,
    primary: AppColors.ink,
    secondary: AppColors.mint,
    surface: AppColors.paper,
    error: const Color(0xFFD85252),
  );
  return _baseTheme(scheme).copyWith(
    scaffoldBackgroundColor: AppColors.cream,
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.paper,
      indicatorColor: AppColors.mintPale,
      elevation: 0,
      height: 68,
    ),
    dividerColor: AppColors.border,
  );
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.mint,
    brightness: Brightness.dark,
    primary: AppColors.mint,
    secondary: AppColors.mint,
    surface: const Color(0xFF142A33),
    error: const Color(0xFFFF8F84),
  );
  return _baseTheme(scheme).copyWith(
    scaffoldBackgroundColor: const Color(0xFF0A1B22),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Color(0xFF10262F),
      indicatorColor: Color(0xFF274A4B),
      elevation: 0,
      height: 68,
    ),
    dividerColor: const Color(0xFF294049),
  );
}

ThemeData _baseTheme(ColorScheme scheme) {
  final textTheme = Typography.material2021().englishLike.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: textTheme.copyWith(
      displaySmall: textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.4,
      ),
      headlineMedium: textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
      ),
      headlineSmall: textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: .55),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.secondary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .7)),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      horizontalTitleGap: 10,
      minLeadingWidth: 34,
      minVerticalPadding: 6,
      visualDensity: VisualDensity.compact,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

Color categoryColor(int index) => const [
  AppColors.coral,
  AppColors.lilac,
  AppColors.sky,
  AppColors.gold,
  AppColors.mintDark,
  Color(0xFFEC7BB8),
  AppColors.muted,
][index % 7];
