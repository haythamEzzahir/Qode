import 'package:flutter/material.dart';

/// App bar with enough room for the square back button of the Figma headers.
/// Flutter 3.29, used by the CI, cannot set this width in the theme.
class QodeAppBar extends AppBar {
  QodeAppBar({super.key, super.title}) : super(leadingWidth: 72);
}
