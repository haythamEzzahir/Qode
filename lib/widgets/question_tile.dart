import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/question.dart';

class QuestionTile extends StatelessWidget {
  const QuestionTile({
    super.key,
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final Question question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = Theme.of(context).colorScheme.primary;
    final notice = question.source.notice;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.statement,
                    style: textTheme.titleMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${question.language} • ${question.level.label}',
                    style: textTheme.bodySmall,
                  ),
                  if (notice.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      notice,
                      style: textTheme.bodySmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: 'Modifier',
              icon: Icon(Icons.edit_outlined, color: accent),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Supprimer',
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
            ),
          ],
        ),
      ),
    );
  }
}
