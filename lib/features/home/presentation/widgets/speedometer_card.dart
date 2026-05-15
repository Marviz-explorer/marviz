import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import 'speedometer_dial.dart';

/// Live speedometer card — the visual hero of MARVIZ AI's home dashboard.
///
/// Contains:
/// - Animated semi-circular dial with current speed
/// - Stats row: AVG, MAX, OVERSPEED count
/// - START RIDE button to begin a tracked ride
///
/// All speed/stat values are mocked for the MVP. Once GPS ride tracking
/// is built, these become live values.
class SpeedometerCard extends StatelessWidget {
  /// Current speed (0 when not riding)
  final double currentSpeed;

  /// Average speed of current/last ride (null if no ride yet)
  final double? avgSpeed;

  /// Max speed reached in current/last ride (null if no ride yet)
  final double? maxSpeed;

  /// Number of overspeed alerts in current/last ride
  final int overspeedCount;

  /// Whether a ride is currently active
  final bool isRideActive;

  /// Callback when START RIDE / STOP RIDE button is tapped
  final VoidCallback? onRidePressed;

  const SpeedometerCard({
    super.key,
    this.currentSpeed = 0,
    this.avgSpeed,
    this.maxSpeed,
    this.overspeedCount = 0,
    this.isRideActive = false,
    this.onRidePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.1,
          colors: [
            AppColors.backgroundElevated,
            AppColors.backgroundCard,
            AppColors.backgroundPrimary,
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNeon.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            // The dial itself
            SpeedometerDial(
              speed: currentSpeed,
              size: 240,
            ),

            const SizedBox(height: 12),

            // Stats row: AVG | MAX | OVERSPEED
            _StatsRow(
              avgSpeed: avgSpeed,
              maxSpeed: maxSpeed,
              overspeedCount: overspeedCount,
            ),

            const SizedBox(height: 24),

            // START RIDE / STOP RIDE button
            AppPrimaryButton(
              label: isRideActive ? 'Stop Ride' : 'Start Ride',
              icon: isRideActive
                  ? Icons.stop_circle_outlined
                  : Icons.motorcycle_rounded,
              onPressed: onRidePressed,
            ),
          ],
        ),
      ),
    );
  }
}

/// Row of three stat columns: AVG, MAX, OVERSPEED
class _StatsRow extends StatelessWidget {
  final double? avgSpeed;
  final double? maxSpeed;
  final int overspeedCount;

  const _StatsRow({
    required this.avgSpeed,
    required this.maxSpeed,
    required this.overspeedCount,
  });

  String _formatSpeed(double? speed) {
    if (speed == null) return '--';
    return speed.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatColumn(
            label: 'AVG',
            value: _formatSpeed(avgSpeed),
            unit: 'KM/H',
          ),
        ),
        _Divider(),
        Expanded(
          child: _StatColumn(
            label: 'MAX',
            value: _formatSpeed(maxSpeed),
            unit: 'KM/H',
          ),
        ),
        _Divider(),
        Expanded(
          child: _StatColumn(
            label: 'OVERSPEED',
            value: overspeedCount.toString(),
            unit: overspeedCount == 1 ? 'ALERT' : 'ALERTS',
            valueColor: overspeedCount > 0
                ? AppColors.danger
                : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color? valueColor;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.unit,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 1.5,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.headlineSmall.copyWith(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 22,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          unit,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 48,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}