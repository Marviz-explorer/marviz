import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('COMMUNITY'),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(letterSpacing: 2),
      ),
      body: _buildComingSoon(),
    );
  }

  Widget _buildComingSoon() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primaryNeon.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: AppColors.neonGlow(intensity: 0.5, radius: 20),
              ),
              child: const Icon(
                Icons.groups_rounded,
                size: 52,
                color: AppColors.primaryNeon,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'RIDER COMMUNITY',
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Share your rides, follow fellow riders, and join group adventures across India.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryNeon.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryNeon.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'COMING SOON',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primaryNeon,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}