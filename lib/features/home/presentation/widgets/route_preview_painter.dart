

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Draws a stylized dotted route preview from origin to destination.
///
/// Two dots at the ends (orange origin, green destination) connected
/// by a wavy dotted curve. Decorative only — not based on real GPS data.
class RoutePreviewPainter extends CustomPainter {
  final double waveOffset;

  RoutePreviewPainter({this.waveOffset = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Start and end points (with padding)
    final start = Offset(20, height * 0.65);
    final end = Offset(width - 20, height * 0.35);

    // Wavy curve — uses two control points for a natural S-shape
    final path = Path();
    path.moveTo(start.dx, start.dy);

    final cp1 = Offset(
      width * 0.35,
      height * 0.15 + waveOffset,
    );
    final cp2 = Offset(
      width * 0.65,
      height * 0.85 - waveOffset,
    );

    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, end.dx, end.dy);

    // Draw the dotted line by sampling points along the path
    _drawDottedPath(canvas, path);

    // Origin dot (orange)
    _drawEndDot(
      canvas,
      start,
      AppColors.primaryNeon,
    );

    // Destination dot (green)
    _drawEndDot(
      canvas,
      end,
      AppColors.success,
    );
  }

  /// Samples points along the path and draws small dots
  void _drawDottedPath(Canvas canvas, Path path) {
    final dotPaint = Paint()
      ..color = AppColors.primaryNeon.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final metrics = path.computeMetrics().first;
    final length = metrics.length;
    const dotSpacing = 8.0;
    final dotCount = (length / dotSpacing).floor();

    for (int i = 1; i < dotCount; i++) {
      final distance = i * dotSpacing;
      final tangent = metrics.getTangentForOffset(distance);
      if (tangent != null) {
        // Vary dot size slightly for a more dynamic look
        final size = i % 3 == 0 ? 2.5 : 1.8;
        canvas.drawCircle(tangent.position, size, dotPaint);
      }
    }
  }

  /// Draws the origin/destination dot with a glowing halo
  void _drawEndDot(Canvas canvas, Offset position, Color color) {
    // Outer glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(position, 10, glowPaint);

    // Outer ring
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(position, 6, ringPaint);

    // Inner solid dot
    final innerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(position, 3, innerPaint);
  }

  @override
  bool shouldRepaint(covariant RoutePreviewPainter oldDelegate) {
    return oldDelegate.waveOffset != waveOffset;
  }
}