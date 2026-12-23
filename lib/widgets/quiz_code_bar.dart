import 'package:flutter/material.dart';

import 'create_quiz_theme.dart';

/// First line of the Figma sheet. Without [onCopy], there is no code to copy.
class QuizCodeBar extends StatelessWidget {
  const QuizCodeBar({super.key, required this.code, this.onCopy});

  final String code;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: Text(
              code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: CreateQuizColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onCopy != null)
            TextButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.file_copy, size: 16),
              label: const Text('Copier'),
            ),
        ],
      ),
    );
  }
}
