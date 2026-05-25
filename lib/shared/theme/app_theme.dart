import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const background = Color(0xFF0F0D0C);
  static const surface = Color(0xFF1C1917);
  static const surfaceVariant = Color(0xFF252120);
  static const divider = Color(0xFF302B28);

  static const textPrimary = Color(0xFFEDE8E0);
  static const textSecondary = Color(0xFF9E9790);
  static const textMuted = Color(0xFF5E5855);

  static const amber = Color(0xFFD4A84B);
  static const rose = Color(0xFFC1788A);
  static const teal = Color(0xFF7AADA8);
  static const sage = Color(0xFF8BA888);
  static const dustyBlue = Color(0xFF7B9BAD);

  static const crisisRed = Color(0xFFB85C5C);
}

abstract final class AppTextStyles {
  static TextStyle mono({
    double fontSize = 12,
    Color color = AppColors.textSecondary,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.06,
  }) =>
      GoogleFonts.dmMono(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
      );

  static TextStyle serif({
    double fontSize = 17,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double height = 1.55,
  }) =>
      GoogleFonts.newsreader(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: height,
      );
}

abstract final class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.amber,
        secondary: AppColors.rose,
        onSurface: AppColors.textPrimary,
        onPrimary: AppColors.background,
        outline: AppColors.divider,
        error: AppColors.crisisRed,
      ),
      textTheme: _buildTextTheme(),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.mono(
          fontSize: 13,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.08,
        ),
        iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 20),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppColors.amber),
        ),
        hintStyle: AppTextStyles.serif(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.amber,
        foregroundColor: AppColors.background,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(3)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariant,
        selectedColor: AppColors.amber.withValues(alpha: 0.18),
        side: const BorderSide(color: AppColors.divider),
        labelStyle: AppTextStyles.mono(fontSize: 11),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.amber
                : AppColors.textMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.amber.withValues(alpha: 0.3)
                : AppColors.divider),
      ),
    );
  }

  static TextTheme _buildTextTheme() => TextTheme(
        bodyLarge: AppTextStyles.serif(fontSize: 18, height: 1.6),
        bodyMedium: AppTextStyles.serif(fontSize: 16, height: 1.55),
        bodySmall: AppTextStyles.serif(
            fontSize: 14, color: AppColors.textSecondary, height: 1.45),
        labelLarge: AppTextStyles.mono(
            fontSize: 12,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500),
        labelMedium:
            AppTextStyles.mono(fontSize: 11, color: AppColors.textSecondary),
        labelSmall:
            AppTextStyles.mono(fontSize: 10, color: AppColors.textMuted),
        titleLarge: AppTextStyles.serif(
            fontSize: 22, fontWeight: FontWeight.w600, height: 1.3),
        titleMedium:
            AppTextStyles.serif(fontSize: 18, fontWeight: FontWeight.w500),
        titleSmall: AppTextStyles.serif(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary),
        headlineMedium: AppTextStyles.serif(
            fontSize: 28, fontWeight: FontWeight.w600, height: 1.2),
      );
}
