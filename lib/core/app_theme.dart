import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/header_icon_box.dart';

/// Colors of the Figma file "Modern Quiz App UI".
class AppColors {
  /// Links, pills and the selected tab.
  static const Color primary = Color(0xFF2120FF);

  /// Round "+" and "next" buttons.
  static const Color primaryDark = Color(0xFF0D0BCC);

  /// Wide form buttons.
  static const Color button = Color(0xFF4D61DE);
  static const Color accent = Color(0xFFC9353F);
  static const Color background = Color(0xFFF5EDE2);
  static const Color surface = Colors.white;

  /// Grey cards placed on a white sheet.
  static const Color surfaceMuted = Color(0xFFF3F3F4);
  static const Color featured = Color(0xFF5D5D5D);
  static const Color navy = Color(0xFF0C092A);
  static const Color textPrimary = Color(0xFF262626);
  static const Color textSecondary = Color(0xFF6D6D6D);
  static const Color hint = Color(0xFF767676);
  static const Color success = Color(0xFF15803D);
  static const Color error = Color(0xFFC9353F);
  static const Color field = Color(0xFFF7F8F9);
  static const Color border = Color(0xFFE8ECF4);
  static const Color track = Color(0xFFD0D0D0);
  static const Color pill = Color(0xFFE7E7E7);
  static const Color softBlue = Color(0xFFC5CEFB);
  static const Color softPink = Color(0xFFFFC2CB);
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 68,
        leadingWidth: 72,
        foregroundColor: AppColors.navy,
        // Dark status bar icons, readable on the cream background.
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: AppColors.navy,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder:
            (_) => const HeaderIconBox(icon: Icons.chevron_left),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected)
                    ? Colors.white
                    : AppColors.textPrimary,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: const TextStyle(
          letterSpacing: 0,
          color: AppColors.hint,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.button,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 48),
          textStyle: const TextStyle(
            letterSpacing: 0,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.button,
          minimumSize: const Size(64, 48),
          textStyle: const TextStyle(
            letterSpacing: 0,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: const BorderSide(color: AppColors.button),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            letterSpacing: 0,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      // Figma uses no extra space between letters.
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          letterSpacing: 0,
          fontSize: 32,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        headlineSmall: TextStyle(
          letterSpacing: 0,
          fontSize: 24,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          letterSpacing: 0,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          letterSpacing: 0,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          letterSpacing: 0,
          fontSize: 16,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          letterSpacing: 0,
          fontSize: 14,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(
          letterSpacing: 0,
          fontSize: 12.5,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        labelLarge: TextStyle(
          letterSpacing: 0,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        labelSmall: TextStyle(
          letterSpacing: 0,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
