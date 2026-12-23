import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

static ThemeData get light => _build(Brightness.light);
static ThemeData get dark => _build(Brightness.dark);

static ThemeData _build(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.coral,
    brightness: brightness,
    ).copyWith(
      primary: AppColors.coral,
      secondary: AppColors.gold,
      surface: isDark ? AppColors.navy : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.navyDeep : AppColors.offWhite,
    );
}
}