import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Eyebrow extends StatelessWidget {
  final String text;
  final Color color;

  const Eyebrow({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: mono(size: 10, weight: FontWeight.w600, color: color, letterSpacing: 2),
    );
  }
}
