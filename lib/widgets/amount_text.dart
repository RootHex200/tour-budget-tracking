import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class AmountText extends StatelessWidget {
  final double value;
  final double size;
  final Color color;
  final bool showSign;
  final String currency;

  const AmountText({
    super.key,
    required this.value,
    this.size = 16,
    required this.color,
    this.showSign = false,
    this.currency = '৳',
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##,##0', 'en_IN');
    final abs = value.abs();
    final formatted = formatter.format(abs);
    final sign = showSign ? (value >= 0 ? '+' : '−') : '';

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: currency,
            style: mono(
              size: size * 0.7,
              weight: FontWeight.w500,
              color: color.withValues(alpha: 0.55),
            ),
          ),
          TextSpan(
            text: ' $sign$formatted',
            style: mono(size: size, weight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
