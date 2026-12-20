import 'package:flutter/material.dart';

class QodeButton extends StatelessWidget {
  const QodeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.outlined = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final iconData = icon;
    final Widget button;
    if (iconData != null) {
      button =
          outlined
              ? OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(iconData),
                label: Text(label),
              )
              : FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(iconData),
                label: Text(label),
              );
    } else {
      button =
          outlined
              ? OutlinedButton(onPressed: onPressed, child: Text(label))
              : FilledButton(onPressed: onPressed, child: Text(label));
    }

    if (!expanded) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
