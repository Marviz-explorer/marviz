import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

// ---- Mock data (spec Section 8) ----------------------------------------

/// Rider's current points — pretend they've ridden ~1240 km, hit some
/// safe-ride milestones, and joined a couple of group rides.
const int _currentPoints = 2840;

/// All level tiers, in order. The rider's current level is whichever
/// tier has the highest [minPoints] ≤ [_currentPoints].
const List<_Level> _levels = [
  _Level('BRONZE', 'Bronze Rider', 0, Color(0xFFCD7F32)),
  _Level('SILVER', 'Silver Rider', 1000, Color(0xFFC0C0C0)),
  _Level('GOLD', 'Gold Rider', 2500, Color(0xFFFFC107)),
  _Level('PLATINUM', 'Platinum Rider', 5000, Color(0xFFE5E4E2)),
  _Level('LEGEND', 'Legend Rider', 10000, Color(0xFFFF6B1A)),
];

const List<_Badge> _badges = [
  _Badge('1000 KM', '1000 km travelled', Icons.straighten_rounded, true),
  _Badge('SAFE RIDER', '50 trips without overspeed',
      Icons.shield_rounded, true),
  _Badge('NIGHT RIDER', '10 rides after sunset',
      Icons.dark_mode_rounded, true),
  _Badge('MOUNTAIN', 'Cross 1500m altitude',
      Icons.terrain_rounded, false),
  _Badge('LONG HAUL', 'Single ride over 500 km',
      Icons.flag_rounded, false),
  _Badge('GROUP LEADER', 'Lead 5 group rides',
      Icons.groups_rounded, false),
];

/// Rewards & Gamification tab — spec Section 8.
///
/// Shows the rider's points balance, current level, progress to the next
/// level, and a grid of earned/locked achievement badges. All mock data
/// for MVP; will hook into Firestore-backed ride stats post-launch.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final level = _resolveLevel(_currentPoints);
    final next = _nextLevel(level);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const _Header(),
            const SizedBox(height: 20),
            _PointsHero(
              points: _currentPoints,
              level: level,
              next: next,
            ),
            const SizedBox(height: 28),
            const _SectionLabel('LEVELS'),
            const SizedBox(height: 14),
            _LevelStrip(currentPoints: _currentPoints),
            const SizedBox(height: 28),
            const _SectionLabel('ACHIEVEMENTS'),
            const SizedBox(height: 14),
            const _BadgeGrid(badges: _badges),
          ],
        ),
      ),
    );
  }
}

// ---- Helpers -----------------------------------------------------------

/// Returns the highest level tier the rider qualifies for.
_Level _resolveLevel(int points) {
  _Level current = _levels.first;
  for (final tier in _levels) {
    if (points >= tier.minPoints) current = tier;
  }
  return current;
}

/// Returns the next level above [current], or null if already at top.
_Level? _nextLevel(_Level current) {
  final i = _levels.indexOf(current);
  if (i < 0 || i >= _levels.length - 1) return null;
  return _levels[i + 1];
}

// ---- Header ------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('REWARDS', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 2),
              Text(
                'Ride more. Ride safer. Level up.',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        Icon(
          Icons.emoji_events_rounded,
          color: AppColors.primaryNeon.withValues(alpha: 0.8),
          size: 28,
        ),
      ],
    );
  }
}

// ---- Points hero card --------------------------------------------------

class _PointsHero extends StatelessWidget {
  final int points;
  final _Level level;
  final _Level? next;

  const _PointsHero({
    required this.points,
    required this.level,
    required this.next,
  });

  @override
  Widget build(BuildContext context) {
    final pointsToNext = next == null ? 0 : (next!.minPoints - points);
    final span = next == null ? 1 : (next!.minPoints - level.minPoints);
    final progress = next == null
        ? 1.0
        : ((points - level.minPoints) / span).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: level.color.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNeon.withValues(alpha: 0.18),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: level.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: level.color.withValues(alpha: 0.6)),
                ),
                child: Text(
                  level.shortLabel,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: level.color,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.bolt_rounded,
                  size: 18, color: AppColors.primaryNeon),
              const SizedBox(width: 4),
              Text('POINTS',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 1.5,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _formatPoints(points),
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.textPrimary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(level.fullLabel, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.backgroundElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryNeon),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            next == null
                ? 'Top tier reached — you are a Legend.'
                : '$pointsToNext pts to ${next!.shortLabel}',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  static String _formatPoints(int n) {
    // 2840 -> "2,840" — easier to read than a raw number.
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i != 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ---- Level strip -------------------------------------------------------

class _LevelStrip extends StatelessWidget {
  final int currentPoints;
  const _LevelStrip({required this.currentPoints});

  @override
  Widget build(BuildContext context) {
    final current = _resolveLevel(currentPoints);

    return SizedBox(
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _levels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final level = _levels[i];
          return _LevelChip(
            level: level,
            isCurrent: level == current,
            isUnlocked: currentPoints >= level.minPoints,
          );
        },
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  final _Level level;
  final bool isCurrent;
  final bool isUnlocked;

  const _LevelChip({
    required this.level,
    required this.isCurrent,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isCurrent
        ? level.color
        : (isUnlocked ? level.color.withValues(alpha: 0.4) : AppColors.border);

    return Container(
      width: 108,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isCurrent ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isUnlocked
                    ? Icons.military_tech_rounded
                    : Icons.lock_outline_rounded,
                size: 18,
                color: isUnlocked ? level.color : AppColors.textTertiary,
              ),
              const Spacer(),
              if (isCurrent)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNeon,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryNeon.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                level.shortLabel,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isUnlocked ? level.color : AppColors.textTertiary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${level.minPoints}+ pts',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- Achievements grid -------------------------------------------------

class _BadgeGrid extends StatelessWidget {
  final List<_Badge> badges;
  const _BadgeGrid({required this.badges});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, i) => _BadgeTile(badge: badges[i]),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final _Badge badge;
  const _BadgeTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    final earned = badge.earned;
    final tint = earned ? AppColors.primaryNeon : AppColors.textTertiary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: earned
              ? AppColors.primaryNeon.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: earned
                  ? AppColors.primaryNeon.withValues(alpha: 0.15)
                  : AppColors.backgroundElevated,
              border: Border.all(
                color: earned
                    ? AppColors.primaryNeon.withValues(alpha: 0.5)
                    : AppColors.border,
              ),
            ),
            child: Icon(
              earned ? badge.icon : Icons.lock_outline_rounded,
              size: 20,
              color: tint,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.title,
            style: AppTextStyles.labelSmall.copyWith(
              color: earned ? AppColors.textPrimary : AppColors.textTertiary,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            badge.description,
            style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---- Reusable section label (same pattern as Trip Planner) ------------

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.primaryNeon,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// ---- Data classes ------------------------------------------------------

class _Level {
  final String shortLabel;
  final String fullLabel;
  final int minPoints;
  final Color color;
  const _Level(this.shortLabel, this.fullLabel, this.minPoints, this.color);
}

class _Badge {
  final String title;
  final String description;
  final IconData icon;
  final bool earned;
  const _Badge(this.title, this.description, this.icon, this.earned);
}