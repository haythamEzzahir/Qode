import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

/// One possible answer of a question.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
    this.letter,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  /// Letter shown before the text: "a", "b", "c" or "d".
  final String? letter;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Lets screen readers say which answer is selected.
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.softBlue : AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: selected ? AppColors.primary : AppShadows.hairline,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                if (letter != null) ...[
                  Text(
                    '$letter)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color:
                          selected ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 21,
                  color: selected ? AppColors.primary : AppColors.track,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
