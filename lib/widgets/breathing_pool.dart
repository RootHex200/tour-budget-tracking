import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class BreathingPool extends StatefulWidget {
  final double pool;
  final double spent;
  final AppPalette palette;

  const BreathingPool({
    super.key,
    required this.pool,
    required this.spent,
    required this.palette,
  });

  @override
  State<BreathingPool> createState() => _BreathingPoolState();
}

class _BreathingPoolState extends State<BreathingPool>
    with TickerProviderStateMixin {
  late AnimationController _breatheCtrl;
  late AnimationController _waveCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _breatheAnim;
  late Animation<double> _midAnim;

  @override
  void initState() {
    super.initState();
    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    )..repeat(reverse: true);

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _breatheAnim = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut),
    );
    _midAnim = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breatheCtrl.dispose();
    _waveCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final pct = widget.spent / widget.pool;
    final remaining = widget.pool - widget.spent;
    final formatter = NumberFormat('#,##,##0', 'en_IN');

    const double size = 270;
    const double ring = 22;
    const double innerSize = size - (ring + 6) * 2;

    return AnimatedBuilder(
      animation: Listenable.merge([_breatheCtrl, _waveCtrl, _pulseCtrl]),
      builder: (context, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer aura
              Transform.scale(
                scale: _breatheAnim.value,
                child: Container(
                  width: size + 36,
                  height: size + 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.primary.withValues(alpha: 0.13 * _breatheCtrl.value + 0.07),
                        p.primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),

              // Progress ring
              CustomPaint(
                size: const Size(size, size),
                painter: _RingPainter(
                  progress: pct,
                  trackColor: p.line,
                  fillColor: p.primary,
                  strokeWidth: ring,
                ),
              ),

              // Inner liquid pool
              Transform.scale(
                scale: _midAnim.value,
                child: Container(
                  width: innerSize,
                  height: innerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.card,
                    boxShadow: [
                      BoxShadow(
                        color: p.line,
                        blurRadius: 0,
                        offset: const Offset(0, 2),
                      ),
                      BoxShadow(
                        color: p.primary.withValues(alpha: 0.1),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Stack(
                    children: [
                      // Wave fill
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: innerSize * (remaining / widget.pool),
                        child: _WaveFill(
                          waveValue: _waveCtrl.value,
                          color: p.primary,
                          innerSize: innerSize,
                        ),
                      ),

                      // Center text
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pool Remaining',
                              style: mono(
                                size: 9,
                                weight: FontWeight.w600,
                                color: p.inkMute,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '৳',
                                    style: mono(
                                      size: 20,
                                      weight: FontWeight.w600,
                                      color: p.ink.withValues(alpha: 0.55),
                                    ),
                                  ),
                                  TextSpan(
                                    text: (remaining / 1000).toStringAsFixed(1),
                                    style: mono(
                                      size: 40,
                                      weight: FontWeight.w600,
                                      color: p.ink,
                                      letterSpacing: -1.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'k',
                                    style: mono(
                                      size: 20,
                                      weight: FontWeight.w600,
                                      color: p.ink.withValues(alpha: 0.55),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'of ৳${formatter.format(widget.pool)} · ${(pct * 100).round()}% used',
                              style: mono(
                                size: 10,
                                weight: FontWeight.w500,
                                color: p.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Live dot badge
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.card,
                    border: Border.all(color: p.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (_, __) => Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.positive.withValues(
                              alpha: 0.4 + 0.6 * _pulseCtrl.value,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'LIVE',
                        style: mono(
                          size: 9,
                          weight: FontWeight.w600,
                          color: p.inkSoft,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaveFill extends StatelessWidget {
  final double waveValue;
  final Color color;
  final double innerSize;

  const _WaveFill({
    required this.waveValue,
    required this.color,
    required this.innerSize,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavePainter(phase: waveValue, color: color),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.12),
              color.withValues(alpha: 0.22),
            ],
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double phase;
  final Color color;

  _WavePainter({required this.phase, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final y = -8 + 10 * sin((x / size.width * 2 * pi) + phase * 2 * pi);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.phase != phase;
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        -pi / 2,
        2 * pi * progress,
        false,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }

    // Quarter tick marks
    for (final t in [0.0, 0.25, 0.5, 0.75]) {
      final angle = t * 2 * pi - pi / 2;
      final r1 = radius - 4;
      final r2 = radius + 4;
      canvas.drawLine(
        Offset(center.dx + r1 * cos(angle), center.dy + r1 * sin(angle)),
        Offset(center.dx + r2 * cos(angle), center.dy + r2 * sin(angle)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.fillColor != fillColor;
}
