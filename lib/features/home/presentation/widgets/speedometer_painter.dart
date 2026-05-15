import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Custom painter for the MARVIZ AI speedometer dial.
///
/// Draws:
/// 1. Outer track arc (dim gray, full sweep)
/// 2. Active arc (orange gradient, from 0 to current speed)
/// 3. Major tick marks every 20 km/h with speed labels
/// 4. Minor tick marks every 10 km/h
/// 5. Outer glow effect on the active arc
///
/// The dial spans 240° from -210° (bottom-left) to 30° (bottom-right),
/// like a real motorcycle instrument cluster.
class SpeedometerPainter extends CustomPainter {
  /// Current speed (0–maxSpeed range)
  final double speed;

  /// Maximum speed shown on the dial
  final double maxSpeed;

  /// Speed at which the warning zone (red) begins
  final double warningSpeed;

  /// Animation value for the active arc fill (0.0 to 1.0)
  /// Allows smooth sweep animation when speed changes
  final double animationValue;

  SpeedometerPainter({
    required this.speed,
    this.maxSpeed = 140,
    this.warningSpeed = 100,
    this.animationValue = 1.0,
  });

  // The dial spans 240° starting from bottom-left going clockwise
  static const double _startAngle = math.pi * 0.75;   // 135° (bottom-left)
  static const double _sweepAngle = math.pi * 1.5;    // 270° total span

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 24;

    _drawOuterTrack(canvas, center, radius);
    _drawActiveArc(canvas, center, radius);
    _drawTicksAndLabels(canvas, center, radius);
    _drawInnerHighlight(canvas, center, radius);
  }

  /// Draws the dim background track (the empty part of the dial)
  void _drawOuterTrack(Canvas canvas, Offset center, double radius) {
    final trackPaint = Paint()
      ..color = AppColors.backgroundElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _startAngle,
      _sweepAngle,
      false,
      trackPaint,
    );
  }

  /// Draws the active orange arc from 0 to current speed
  void _drawActiveArc(Canvas canvas, Offset center, double radius) {
    final speedRatio = (speed / maxSpeed).clamp(0.0, 1.0);
    final sweep = _sweepAngle * speedRatio * animationValue;

    if (sweep <= 0) return;

    // Gradient: orange (low speeds) → deeper orange → red (high speeds)
    final gradient = SweepGradient(
      center: Alignment.center,
      startAngle: _startAngle,
      endAngle: _startAngle + _sweepAngle,
      colors: const [
        AppColors.primaryNeonLight,    // 0 km/h
        AppColors.primaryNeon,          // mid range
        AppColors.primaryNeonDark,     // higher
        AppColors.danger,               // warning zone
      ],
      stops: const [0.0, 0.45, 0.7, 1.0],
    );

    final activePaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _startAngle,
      sweep,
      false,
      activePaint,
    );

    // Outer glow effect — soft orange halo around the active arc
    final glowPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..color = AppColors.primaryNeon.withValues(alpha: 0.6);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _startAngle,
      sweep,
      false,
      glowPaint,
    );
  }

  /// Draws tick marks at every 10 km/h and labels every 20 km/h
  void _drawTicksAndLabels(Canvas canvas, Offset center, double radius) {
    final tickPaint = Paint()
      ..color = AppColors.textTertiary
      ..strokeWidth = 1.5;

    final majorTickPaint = Paint()
      ..color = AppColors.textSecondary
      ..strokeWidth = 2.5;

    // Total number of minor ticks (every 10 km/h up to maxSpeed)
    final tickCount = (maxSpeed / 10).round();

    for (int i = 0; i <= tickCount; i++) {
      final tickSpeed = i * 10.0;
      final isMajor = i % 2 == 0; // Major every 20 km/h
      final angleRatio = i / tickCount;
      final angle = _startAngle + _sweepAngle * angleRatio;

      // Tick line endpoints
      final outerRadius = radius - 22;
      final innerRadius = isMajor ? outerRadius - 12 : outerRadius - 7;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );

      canvas.drawLine(
        innerPoint,
        outerPoint,
        isMajor ? majorTickPaint : tickPaint,
      );

      // Label for major ticks
      if (isMajor && tickSpeed <= maxSpeed) {
        final labelRadius = innerRadius - 16;
        final labelPosition = Offset(
          center.dx + labelRadius * math.cos(angle),
          center.dy + labelRadius * math.sin(angle),
        );

        final isWarning = tickSpeed >= warningSpeed;
        final textPainter = TextPainter(
          text: TextSpan(
            text: tickSpeed.toInt().toString(),
            style: TextStyle(
              color: isWarning
                  ? AppColors.danger
                  : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Audiowide',
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            labelPosition.dx - textPainter.width / 2,
            labelPosition.dy - textPainter.height / 2,
          ),
        );
      }
    }
  }

  /// Inner highlight — a very subtle inner ring for depth
  void _drawInnerHighlight(Canvas canvas, Offset center, double radius) {
    final innerPaint = Paint()
      ..color = AppColors.primaryNeon.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius - 60, innerPaint);
  }

  @override
  bool shouldRepaint(covariant SpeedometerPainter oldDelegate) {
    return oldDelegate.speed != speed ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.maxSpeed != maxSpeed;
  }
}