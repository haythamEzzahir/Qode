import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Round avatar with the first letters of a name.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.background = AppColors.softPink,
  });

  final String name;
  final double size;
  final Color background;

  String get _initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2);
    return words.map((w) => w.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: Border.all(color: AppShadows.hairline),
        ),
        child:
            initials.isEmpty
                ? Icon(
                  Icons.person_rounded,
                  size: size * 0.55,
                  color: AppColors.textPrimary,
                )
                : Text(
                  initials,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
      ),
    );
  }
}
