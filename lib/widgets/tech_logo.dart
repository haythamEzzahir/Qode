import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Logo of a programming language on a white rounded tile, readable on any
/// background. A language without a logo gets a "code" symbol.
class TechLogo extends StatelessWidget {
  const TechLogo({super.key, required this.language, this.size = 44});

  final String language;
  final double size;

  static String? assetOf(String language) {
    final name = switch (language.trim().toLowerCase()) {
      'dart' => 'dart',
      'python' => 'python',
      'java' => 'java',
      'javascript' => 'javascript',
      'c' => 'c',
      'c++' => 'cpp',
      'php' => 'php',
      'sql' => 'sql',
      _ => null,
    };
    return name == null ? null : 'assets/images/logo_$name.png';
  }

  @override
  Widget build(BuildContext context) {
    final asset = assetOf(language);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(size * 0.24),
          border: Border.all(color: AppShadows.hairline),
          boxShadow: size >= 36 ? AppShadows.card : null,
        ),
        child:
            asset == null
                ? Icon(
                  Icons.data_object_rounded,
                  size: size * 0.68,
                  color: AppColors.primary,
                )
                : Image.asset(asset, filterQuality: FilterQuality.medium),
      ),
    );
  }
}
