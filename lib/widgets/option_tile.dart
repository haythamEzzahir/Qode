import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Une réponse possible à une question.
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

  /// Lettre affichée avant le texte : "a", "b", "c" ou "d".
  final String? letter;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Indique aux lecteurs d'écran si la réponse est sélectionnée.
      button: true,
      selected: selected,
      child: Material(
        // Fond et bordure différents si la réponse est sélectionnée.
        color: selected ? const Color(0xFFEDEFFD) : const Color(0xFFF9F9F9),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(
            color: selected ? AppColors.primary : const Color(0xFFDADADA),
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                if (letter != null) ...[
                  Text(
                    '$letter)',
                    style: const TextStyle(
                      color: Color(0xFF3D3D3D),
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Color(0xFF3D3D3D),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Bouton radio : coché ou non.
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.hint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
