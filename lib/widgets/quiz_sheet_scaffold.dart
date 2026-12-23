import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'create_quiz_theme.dart';

/// Sheet layout of the creation, share and question flows: translucent header,
/// rounded white content sheet.
class QuizSheetScaffold extends StatelessWidget {
  const QuizSheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return CreateQuizTheme(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child:
                          canPop
                              ? HeaderIconButton(
                                icon: Icons.chevron_left,
                                tooltip: 'Retour',
                                onPressed:
                                    () => Navigator.of(context).maybePop(),
                              )
                              : null,
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    SizedBox(width: 48, child: action),
                  ],
                ),
              ),
              Expanded(
                child: Material(
                  color: AppColors.surface,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppShadows.hairline),
                      ),
                    ),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
