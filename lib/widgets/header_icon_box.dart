import 'package:flutter/material.dart';

/// White square icon of the Figma headers (back, close).
class HeaderIconBox extends StatelessWidget {
  const HeaderIconBox({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECF4)),
      ),
      child: Icon(icon, size: 24, color: const Color(0xFF1E232C)),
    );
  }
}
