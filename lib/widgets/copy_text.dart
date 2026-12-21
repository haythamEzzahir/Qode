import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies [text] and tells the user whether it worked (BR-12).
Future<void> copyText(
  BuildContext context, {
  required String text,
  required String successMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  var message = successMessage;
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } on PlatformException {
    message = 'Copie impossible. Réessayez.';
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
