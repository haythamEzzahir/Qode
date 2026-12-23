import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/header_icon_box.dart';

/// System-inspired palette: cool grouped canvas, pure white surfaces,
/// high-contrast labels and a single electric blue accent.
class AppColors {
  static const Color primary = Color(0xFF0A6CFF);
  static const Color primaryDark = Color(0xFF0052CC);
  static const Color button = Color(0xFF0A6CFF);
  static const Color accent = Color(0xFFC82E37);
  static const Color background = Color(0xFFF2F2F7);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF7F7FA);
  static const Color featured = Color(0xFF101828);
  static const Color navy = Color(0xFF0F172A);
  static const Color textPrimary = Color(0xFF111317);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color hint = Color(0xFF8E8E93);
  static const Color success = Color(0xFF1E9E52);
  static const Color error = Color(0xFFD92D20);
  static const Color field = Color(0xFFF2F2F7);
  static const Color border = Color(0xFFE5E5EA);
  static const Color track = Color(0xFFDCDCE2);
  static const Color pill = Color(0xFFE9E9EE);
  static const Color softBlue = Color(0xFFE3EEFF);
  static const Color softPink = Color(0xFFFFE7EA);
}

/// Shared corner radii, from compact controls to large grouped cards.
class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double pill = 999;
}

/// Diffuse, semi-transparent shadows instead of heavy borders.
class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D111317), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x06111117), blurRadius: 6, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1F111317), blurRadius: 28, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0D111317), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const Color hairline = Color(0x1A3C3C43);
}

/// Short, ease-out motion with a reduced-motion fallback.
abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 130);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 220);
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve sheet = Curves.fastOutSlowIn;

  static Duration duration(BuildContext context, [Duration value = standard]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : value;
}

class AppTheme {
  /// Status bar blends into the page and the system navigation bar matches
  /// the light canvas with dark icons, like a native iOS app.
  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.softBlue,
      onPrimaryContainer: Color(0xFF0046B8),
      secondary: Color(0xFF475569),
      onSecondary: Colors.white,
      secondaryContainer: AppColors.surfaceMuted,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppColors.accent,
      onTertiary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.softPink,
      onErrorContainer: Color(0xFF8E1C22),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.background,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.border,
      outlineVariant: AppColors.track,
      shadow: AppColors.navy,
      scrim: Color(0x80000000),
      inverseSurface: AppColors.featured,
      onInverseSurface: Colors.white,
      inversePrimary: Color(0xFFB4D4FF),
    );

    return ThemeData(
      useMaterial3: true,
      platform: TargetPlatform.iOS,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      highlightColor: AppColors.primary.withValues(alpha: 0.08),
      hoverColor: AppColors.primary.withValues(alpha: 0.04),
      // Horizontal edge-swipe navigation on every platform, with reduced-motion
      // support from CupertinoRouteTransitionMixin.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const CupertinoPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.featured.withValues(alpha: 0.94),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xF2F2F7F2),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 56,
        foregroundColor: AppColors.textPrimary,
        systemOverlayStyle: overlayStyle,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder:
            (_) => const HeaderIconBox(icon: Icons.chevron_left),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceMuted,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        side: const BorderSide(color: AppShadows.hairline),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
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
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppShadows.hairline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: const TextStyle(
          letterSpacing: 0,
          color: AppColors.hint,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.button,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.track,
          disabledForegroundColor: AppColors.hint,
          elevation: 0,
          minimumSize: const Size(64, 52),
          textStyle: const TextStyle(
            letterSpacing: -0.1,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 52),
          textStyle: const TextStyle(
            letterSpacing: -0.1,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppShadows.hairline, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            letterSpacing: 0,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: Color(0xFFC7C7CC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppShadows.hairline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.track,
        circularTrackColor: AppColors.track,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimary.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        waitDuration: const Duration(milliseconds: 350),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: AppColors.track, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.track,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.hint,
        ),
      ),
      // Size-specific tracking: negative on display text, near zero on body,
      // slightly positive on small labels. Figures stay tabular for scores.
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          letterSpacing: -1,
          fontSize: 36,
          height: 1.08,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        headlineMedium: TextStyle(
          letterSpacing: -0.8,
          fontSize: 32,
          height: 1.12,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        headlineSmall: TextStyle(
          letterSpacing: -0.5,
          fontSize: 24,
          height: 1.15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        titleLarge: TextStyle(
          letterSpacing: -0.3,
          fontSize: 19,
          height: 1.2,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        titleMedium: TextStyle(
          letterSpacing: -0.15,
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        titleSmall: TextStyle(
          letterSpacing: -0.1,
          fontSize: 15,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          letterSpacing: 0,
          fontSize: 16,
          height: 1.42,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          letterSpacing: 0,
          fontSize: 14,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(
          letterSpacing: 0.1,
          fontSize: 12.5,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        labelLarge: TextStyle(
          letterSpacing: -0.1,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(
          letterSpacing: 0.1,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
        labelSmall: TextStyle(
          letterSpacing: 0.3,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
