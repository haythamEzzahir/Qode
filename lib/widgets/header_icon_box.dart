import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Circular translucent icon button of the iOS-style headers.
class HeaderIconBox extends StatelessWidget {
  const HeaderIconBox({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: AppShadows.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Icon(icon, size: 22, color: AppColors.textPrimary),
    );
  }
}
