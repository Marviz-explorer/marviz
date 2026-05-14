import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Home dashboard — Chunk 2 onwards will add: header, bike card,
/// speedometer, quick actions, weekly stats, upcoming trips, subscription.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppLogo(size: 64, showTagline: false, showText: false),
                const SizedBox(height: 32),
                userAsync.when(
                  data: (user) {
                    if (user == null) {
                      return Text('Loading...', style: AppTextStyles.bodyLarge);
                    }
                    return Column(
                      children: [
                        Text(
                          'WELCOME, ${user.name.toUpperCase()}',
                          style: AppTextStyles.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.bikeName,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.primaryNeon,
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const CircularProgressIndicator(
                    color: AppColors.primaryNeon,
                  ),
                  error: (e, _) => Text(
                    'Error: $e',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Dashboard coming in next chunks',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}