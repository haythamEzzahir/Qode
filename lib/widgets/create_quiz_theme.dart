import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'header_icon_box.dart';

/// Keeps the creation flow on the same system surfaces and controls as the rest
/// of the app.
class CreateQuizTheme extends StatelessWidget {
  const CreateQuizTheme({super.key, required this.child});

  final Widget child;

  static const _buttonPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 15,
  );
  static const _buttonText = TextStyle(
    letterSpacing: -0.1,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
  );

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(primary: AppColors.button),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.field,
          hintStyle: const TextStyle(color: AppColors.hint),
          border: _border(Colors.transparent),
          enabledBorder: _border(Colors.transparent),
          focusedBorder: _border(AppColors.button),
          errorBorder: _border(base.colorScheme.error),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.button,
            foregroundColor: Colors.white,
            textStyle: _buttonText,
            padding: _buttonPadding,
            shape: _buttonShape,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.button,
            textStyle: _buttonText,
            side: const BorderSide(color: AppShadows.hairline),
            padding: _buttonPadding,
            shape: _buttonShape,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),
      ),
      child: child,
    );
  }
}

/// Circular translucent icon button of the iOS-style headers.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      icon: HeaderIconBox(icon: icon),
    );
  }
}
