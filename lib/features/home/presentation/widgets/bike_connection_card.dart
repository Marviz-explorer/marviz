import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/domain/entities/user_model.dart';

/// Hero card showing bike connection status and quick stats.
///
/// Shows:
/// - Connection status pill (CONNECTED / NOT CONNECTED)
/// - Bluetooth indicator icon
/// - Bike name (from user's Firestore profile)
/// - Last ride timestamp
/// - Stat row: fuel %, today's distance, battery voltage
///
/// All sensor data is mocked for the MVP. Once IoT bike integration
/// is added, these stats become live readings.
class BikeConnectionCard extends StatelessWidget {
  final UserModel user;

  /// Mock data — replace with real bike sensor readings later.
  final bool isConnected;
  final int fuelPercent;
  final double distanceKmToday;
  final double batteryVoltage;
  final String lastRideText;

  const BikeConnectionCard({
    super.key,
    required this.user,
    this.isConnected = true,
    this.fuelPercent = 64,
    this.distanceKmToday = 42,
    this.batteryVoltage = 12.4,
    this.lastRideText = 'Last ride: 2 hours ago',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.backgroundCard,
            AppColors.backgroundElevated,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Decorative motorcycle silhouette in the background
          Positioned(
            right: -10,
            top: 8,
            bottom: 8,
            child: Opacity(
              opacity: 0.07,
              child: Icon(
                Icons.motorcycle_rounded,
                size: 140,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Status pill + Bluetooth icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ConnectionPill(isConnected: isConnected),
                    Icon(
                      isConnected
                          ? Icons.bluetooth_connected_rounded
                          : Icons.bluetooth_disabled_rounded,
                      size: 20,
                      color: isConnected
                          ? AppColors.primaryNeon
                          : AppColors.textTertiary,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Bike name
                Text(
                  user.bikeName.toUpperCase(),
                  style: AppTextStyles.headlineMedium.copyWith(
                    fontSize: 24,
                    letterSpacing: 1.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                // Last ride subtitle
                Text(
                  lastRideText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 20),

                // Divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.border,
                        AppColors.border.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Stats row: Fuel, Distance, Battery
                Row(
                  children: [
                    Expanded(
                      child: _StatCell(
                        icon: Icons.local_gas_station_rounded,
                        value: '$fuelPercent%',
                        label: 'FUEL',
                      ),
                    ),
                    _VerticalDivider(),
                    Expanded(
                      child: _StatCell(
                        icon: Icons.alt_route_rounded,
                        value: '${distanceKmToday.toInt()} KM',
                        label: 'TODAY',
                      ),
                    ),
                    _VerticalDivider(),
                    Expanded(
                      child: _StatCell(
                        icon: Icons.battery_charging_full_rounded,
                        value: '${batteryVoltage}V',
                        label: 'BATTERY',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "CONNECTED" or "NOT CONNECTED" status pill with a pulsing dot.
class _ConnectionPill extends StatelessWidget {
  final bool isConnected;

  const _ConnectionPill({required this.isConnected});

  @override
  Widget build(BuildContext context) {
    final Color color = isConnected ? AppColors.success : AppColors.textTertiary;
    final String label = isConnected ? 'CONNECTED' : 'NOT CONNECTED';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: isConnected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              letterSpacing: 1.2,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A single stat cell with icon, value, and label.
class _StatCell extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCell({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primaryNeon),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 1.2,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}