import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Elevated white sheet with a soft secondary layer underneath.
class StackedSheet extends StatelessWidget {
  const StackedSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 16,
          right: 16,
          bottom: 0,
          height: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 11),
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppShadows.hairline),
            boxShadow: AppShadows.card,
          ),
          child: child,
        ),
      ],
    );
  }
}
