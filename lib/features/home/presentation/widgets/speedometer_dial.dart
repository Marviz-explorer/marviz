import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'speedometer_painter.dart';

/// Animated semi-circular speedometer dial.
///
/// Sweeps from 0 to the target [speed] when the widget first appears
/// or when speed changes. Center displays the current speed value
/// and "KM/H" label.
class SpeedometerDial extends StatefulWidget {
  /// Current speed in km/h
  final double speed;

  /// Maximum speed shown on the dial (default 140)
  final double maxSpeed;

  /// Size of the dial (width and height)
  final double size;

  const SpeedometerDial({
    super.key,
    required this.speed,
    this.maxSpeed = 140,
    this.size = 240,
  });

  @override
  State<SpeedometerDial> createState() => _SpeedometerDialState();
}

class _SpeedometerDialState extends State<SpeedometerDial>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    // Start the sweep animation when first shown
    _controller.forward();
  }

  @override
  void didUpdateWidget(SpeedometerDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Custom painted dial
          AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                size: Size(widget.size, widget.size),
                painter: SpeedometerPainter(
                  speed: widget.speed,
                  maxSpeed: widget.maxSpeed,
                  animationValue: _animation.value,
                ),
              );
            },
          ),
          // Center display with speed value
          _CenterSpeedDisplay(speed: widget.speed),
        ],
      ),
    );
  }
}

/// Center hexagon-style display showing current speed + KM/H label
class _CenterSpeedDisplay extends StatelessWidget {
  final double speed;

  const _CenterSpeedDisplay({required this.speed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.primaryNeon.withValues(alpha: 0.18),
            AppColors.backgroundCard,
          ],
          stops: const [0.0, 1.0],
        ),
        border: Border.all(
          color: AppColors.primaryNeon.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNeon.withValues(alpha: 0.3),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            speed.toInt().toString(),
            style: AppTextStyles.displayLarge.copyWith(
              color: AppColors.primaryNeon,
              fontSize: 48,
              height: 1.0,
              shadows: [
                Shadow(
                  color: AppColors.primaryNeon.withValues(alpha: 0.6),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'KM/H',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 3,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}