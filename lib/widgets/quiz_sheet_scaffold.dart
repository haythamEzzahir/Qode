import 'package:flutter/material.dart';

import 'create_quiz_theme.dart';

/// Page layout of the "Create Quiz" Figma frames: beige header, white sheet.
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
        backgroundColor: CreateQuizColors.header,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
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
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(
                          color: CreateQuizColors.title,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 48, child: action),
                  ],
                ),
              ),
              Expanded(
                child: Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: SizedBox(width: double.infinity, child: child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
