import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// First line of the sheet. Without [onCopy], there is no code to copy.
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
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (onCopy != null)
            TextButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.file_copy_outlined, size: 17),
              label: const Text('Copier'),
            ),
        ],
      ),
    );
  }
}
