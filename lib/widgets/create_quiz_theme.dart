import 'package:flutter/material.dart';

import 'header_icon_box.dart';

/// Colors read from the "Create Quiz" and "Share" Figma frames.
class CreateQuizColors {
  static const Color header = Color(0xFFF5EDE2);
  static const Color button = Color(0xFF4D61DE);
  static const Color link = Color(0xFF1F1FFF);
  static const Color title = Color(0xFF0C092A);
  static const Color text = Color(0xFF3F3F46);
  static const Color field = Color(0xFFF9F9F9);
  static const Color fieldBorder = Color(0xFFE2E2E2);
  static const Color track = Color(0xFFD0D0D0);
  static const Color pill = Color(0xFFE7E7E7);
  static const Color badge = Color(0xFFC9353F);
}

/// Applies the Figma look to the Dev 4 screens only.
/// The other screens use the shared theme (lib/core/app_theme.dart).
class CreateQuizTheme extends StatelessWidget {
  const CreateQuizTheme({super.key, required this.child});

  final Widget child;

  static const _buttonPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 16,
  );
  static const _buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(6),
  );

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: CreateQuizColors.button,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: CreateQuizColors.field,
          hintStyle: const TextStyle(color: Color(0xFF7A7A85)),
          border: _border(CreateQuizColors.fieldBorder),
          enabledBorder: _border(CreateQuizColors.fieldBorder),
          focusedBorder: _border(CreateQuizColors.button),
          errorBorder: _border(base.colorScheme.error),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: CreateQuizColors.button,
            foregroundColor: Colors.white,
            textStyle: _buttonText,
            padding: _buttonPadding,
            shape: _buttonShape,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: CreateQuizColors.button,
            textStyle: _buttonText,
            side: const BorderSide(color: CreateQuizColors.button),
            padding: _buttonPadding,
            shape: _buttonShape,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: CreateQuizColors.link),
        ),
      ),
      child: child,
    );
  }
}

/// White square button of the Figma header (back, close, share).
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
