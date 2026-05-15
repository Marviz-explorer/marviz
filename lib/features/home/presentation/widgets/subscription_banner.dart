import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Subscription upgrade banner — promotes Pro and Premium plans.
///
/// Visual hierarchy: dark card matching the rest of the dashboard,
/// one clear orange CTA, subtle orange highlight on the recommended plan only.
class SubscriptionBanner extends StatelessWidget {
  final VoidCallback? onUpgradeTapped;
  final VoidCallback? onProTapped;
  final VoidCallback? onPremiumTapped;

  const SubscriptionBanner({
    super.key,
    this.onUpgradeTapped,
    this.onProTapped,
    this.onPremiumTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.primaryNeon,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryNeon.withValues(alpha: 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'GO PREMIUM',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textPrimary,
                letterSpacing: 2.5,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Outer card — plain dark like other dashboard sections.
        // No orange tint, no glow, no bright border. Matches Bike Card style.
        Container(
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: premium icon + current plan + tagline
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundElevated,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryNeon.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.primaryNeon,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CurrentPlanPill(),
                        const SizedBox(height: 4),
                        Text(
                          'Unlock advanced safety features',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Plan cards: Pro (recommended) + Premium
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _MiniPlanCard(
                        name: 'PRO',
                        price: '₹199',
                        period: '/mo',
                        features: const [
                          'Crash Detection',
                          'SOS Alerts',
                          'Smart Routing',
                        ],
                        isRecommended: true,
                        onTap: onProTapped,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniPlanCard(
                        name: 'PREMIUM',
                        price: '₹399',
                        period: '/mo',
                        features: const [
                          'Full AI Suite',
                          'Community Tools',
                          'Priority Support',
                        ],
                        isRecommended: false,
                        onTap: onPremiumTapped,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Upgrade button — the one orange focal point
              GestureDetector(
                onTap: onUpgradeTapped,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.primaryNeon,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryNeon.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'UPGRADE NOW',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: const Color(0xFF1A0A00),
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF1A0A00),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentPlanPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: AppColors.textTertiary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'FREE PLAN',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 1.5,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlanCard extends StatelessWidget {
  final String name;
  final String price;
  final String period;
  final List<String> features;
  final bool isRecommended;
  final VoidCallback? onTap;

  const _MiniPlanCard({
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    required this.isRecommended,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // Subtle inner card — slightly darker than outer card for separation
          color: AppColors.backgroundPrimary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isRecommended
                ? AppColors.primaryNeon.withValues(alpha: 0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Plan name + BEST badge (only on recommended)
            Row(
              children: [
                Text(
                  name,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    letterSpacing: 1.4,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isRecommended) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNeon.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: AppColors.primaryNeon.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'BEST',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primaryNeon,
                        fontSize: 8,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),

            // Price — orange only on the recommended plan
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: isRecommended
                        ? AppColors.primaryNeon
                        : AppColors.textPrimary,
                    fontSize: 20,
                    height: 1.0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    period,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Features list — subtle checkmarks
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 11,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        feature,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}