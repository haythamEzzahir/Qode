import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'header_icon_box.dart';

/// Page layout of the login and register forms: scrollable grouped content and
/// a footer link centered at the bottom.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.children,
    required this.footerText,
    required this.footerAction,
    required this.onFooterPressed,
    this.showBack = false,
    this.onBack,
  });

  final List<Widget> children;
  final String footerText;
  final String footerAction;
  final VoidCallback? onFooterPressed;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    // Keeps the form at most 480 wide on tablets and in landscape.
    final width = MediaQuery.sizeOf(context).width;
    final side = math.max(24.0, (width - 480) / 2);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 8, side, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 48,
                      child:
                          showBack
                              ? Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  tooltip: 'Retour',
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                  onPressed: onBack,
                                  icon: const HeaderIconBox(
                                    icon: Icons.chevron_left,
                                  ),
                                ),
                              )
                              : null,
                    ),
                    const SizedBox(height: 16),
                    ...children,
                    const SizedBox(height: 24),
                    const Spacer(),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          footerText,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        TextButton(
                          onPressed: onFooterPressed,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: Text(footerAction),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
