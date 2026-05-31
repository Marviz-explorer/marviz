import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

// ---- Mock data (spec Section 7) ----------------------------------------

const List<String> _trendingTags = [
  '#WesternGhats',
  '#SoloRide',
  '#WeekendEscape',
  '#HimalayaRun',
  '#NightRiders',
  '#CoorgTrails',
];

const List<_Post> _feed = [
  _Post(
    id: 'p1',
    author: 'Arjun Mehta',
    handle: '@arjun.rides',
    timeAgo: '2h ago',
    caption:
        'Sunrise over the Ghats — 220 km of pure flow. The road was empty, '
        'the air was cold, the bike was happy. #WesternGhats #SoloRide',
    likes: 248,
    comments: 32,
    routeFrom: 'BENGALURU',
    routeTo: 'OOTY',
    distanceKm: 220,
    accent: Color(0xFFFF6B1A),
    liked: true,
  ),
  _Post(
    id: 'p2',
    author: 'Priya Iyer',
    handle: '@priya.twowheels',
    timeAgo: '6h ago',
    caption:
        'Day 3 of the Coorg loop done. Coffee plantations, mountain mist, '
        'no signal. Recommended. #CoorgTrails #WeekendEscape',
    likes: 412,
    comments: 58,
    routeFrom: 'CHENNAI',
    routeTo: 'COORG',
    distanceKm: 480,
    accent: Color(0xFF00E676),
    liked: false,
  ),
  _Post(
    id: 'p3',
    author: 'Ravi Kumar',
    handle: '@ravi.nightrider',
    timeAgo: '1d ago',
    caption:
        'ECR moonlight ride with the squad. 6 bikes, 0 helmets unbuckled. '
        'Stay safe out there. #NightRiders',
    likes: 189,
    comments: 21,
    routeFrom: 'CHENNAI',
    routeTo: 'PONDICHERRY',
    distanceKm: 160,
    accent: Color(0xFFFFC107),
    liked: false,
  ),
  _Post(
    id: 'p4',
    author: 'Karthik R.',
    handle: '@karthik.himalaya',
    timeAgo: '2d ago',
    caption:
        'Crossed Khardung La today. 18,380 ft. Bike held up. Lungs barely '
        'did. Worth every kilometre. #HimalayaRun',
    likes: 1240,
    comments: 156,
    routeFrom: 'LEH',
    routeTo: 'KHARDUNG LA',
    distanceKm: 39,
    accent: Color(0xFFFFA060),
    liked: true,
  ),
];

/// Community feed — spec Section 7.
///
/// Travel posts with photos, captions, hashtags, and like/comment/share
/// actions. All mock data for the MVP; the post-image area uses a
/// stylized gradient placeholder showing route + distance, since real
/// rider photos aren't part of the MVP data model yet.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  // Local copy so taps toggle the like state in-session.
  late List<_Post> _posts;

  @override
  void initState() {
    super.initState();
    _posts = [..._feed];
  }

  void _toggleLike(String id) {
    setState(() {
      _posts = _posts
          .map((p) => p.id == id
              ? p.copyWith(
                  liked: !p.liked,
                  likes: p.liked ? p.likes - 1 : p.likes + 1,
                )
              : p)
          .toList();
    });
  }

  void _showComingSoon(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$what coming soon'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Header(onPost: () => _showComingSoon('New post')),
            ),
            const SizedBox(height: 18),
            _TrendingTags(
              tags: _trendingTags,
              onTagTap: (t) => _showComingSoon(t),
            ),
            const SizedBox(height: 22),
            for (var i = 0; i < _posts.length; i++)
              Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 0, 20, i == _posts.length - 1 ? 0 : 14),
                child: _PostCard(
                  post: _posts[i],
                  onLike: () => _toggleLike(_posts[i].id),
                  onComment: () => _showComingSoon('Comments'),
                  onShare: () => _showComingSoon('Share'),
                  onFollow: () =>
                      _showComingSoon('Follow ${_posts[i].author}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---- Header ------------------------------------------------------------

class _Header extends StatelessWidget {
  final VoidCallback onPost;
  const _Header({required this.onPost});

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
              Text('COMMUNITY', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 2),
              Text(
                'Stories from the road.',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPost,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryNeon.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColors.primaryNeon.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded,
                      size: 16, color: AppColors.primaryNeon),
                  const SizedBox(width: 4),
                  Text(
                    'POST',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryNeon,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---- Trending hashtags strip -------------------------------------------

class _TrendingTags extends StatelessWidget {
  final List<String> tags;
  final ValueChanged<String> onTagTap;

  const _TrendingTags({required this.tags, required this.onTagTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: tags.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTagTap(tags[i]),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  tags[i],
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primaryNeon,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---- Post card ---------------------------------------------------------

class _PostCard extends StatelessWidget {
  final _Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onFollow;

  const _PostCard({
    required this.post,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PostHeader(post: post, onFollow: onFollow),
          _PostImagePlaceholder(post: post),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Caption(text: post.caption),
                const SizedBox(height: 12),
                _ActionRow(
                  liked: post.liked,
                  likes: post.likes,
                  comments: post.comments,
                  onLike: onLike,
                  onComment: onComment,
                  onShare: onShare,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PostHeader extends StatelessWidget {
  final _Post post;
  final VoidCallback onFollow;
  const _PostHeader({required this.post, required this.onFollow});

  @override
  Widget build(BuildContext context) {
    final initials = post.author
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? '' : w[0])
        .take(2)
        .join()
        .toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.backgroundElevated,
              border: Border.all(
                color: AppColors.primaryNeon.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primaryNeon,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.author, style: AppTextStyles.titleSmall),
                const SizedBox(height: 1),
                Text(
                  '${post.handle} · ${post.timeAgo}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onFollow,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.primaryNeon.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  'FOLLOW',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primaryNeon,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stylized image placeholder — gradient + route, no real photos yet.
class _PostImagePlaceholder extends StatelessWidget {
  final _Post post;
  const _PostImagePlaceholder({required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            post.accent.withValues(alpha: 0.4),
            AppColors.backgroundElevated,
            AppColors.backgroundCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative diagonal stripes for a poster-like feel.
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.12,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        post.accent,
                        Colors.transparent,
                        post.accent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Route label
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.trip_origin,
                        size: 14, color: post.accent),
                    const SizedBox(width: 6),
                    Text(
                      post.routeFrom,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    const Icon(Icons.place_rounded,
                        size: 14, color: AppColors.success),
                    const SizedBox(width: 6),
                    Text(
                      post.routeTo,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${post.distanceKm} KM',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          // Top-right route ribbon
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.backgroundPrimary
                    .withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: post.accent.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.route_rounded,
                      size: 12, color: post.accent),
                  const SizedBox(width: 4),
                  Text(
                    'RIDE',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: post.accent,
                      letterSpacing: 1.5,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Caption with hashtags highlighted in orange.
class _Caption extends StatelessWidget {
  final String text;
  const _Caption({required this.text});

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.bodyMedium.copyWith(
      color: AppColors.textPrimary,
      height: 1.45,
    );
    final tagStyle = base.copyWith(
      color: AppColors.primaryNeon,
    );

    final spans = <TextSpan>[];
    final pattern = RegExp(r'(#\w+)');
    var last = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      spans.add(TextSpan(text: match.group(0), style: tagStyle));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }

    return RichText(
      text: TextSpan(style: base, children: spans),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final bool liked;
  final int likes;
  final int comments;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  const _ActionRow({
    required this.liked,
    required this.likes,
    required this.comments,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Action(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
          label: _formatCount(likes),
          color: liked ? AppColors.danger : AppColors.textSecondary,
          onTap: onLike,
        ),
        const SizedBox(width: 18),
        _Action(
          icon: Icons.mode_comment_outlined,
          label: _formatCount(comments),
          color: AppColors.textSecondary,
          onTap: onComment,
        ),
        const Spacer(),
        _Action(
          icon: Icons.share_outlined,
          label: 'Share',
          color: AppColors.textSecondary,
          onTap: onShare,
        ),
      ],
    );
  }

  static String _formatCount(int n) {
    if (n < 1000) return '$n';
    final k = (n / 1000);
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _Action({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Data class --------------------------------------------------------

class _Post {
  final String id;
  final String author;
  final String handle;
  final String timeAgo;
  final String caption;
  final int likes;
  final int comments;
  final String routeFrom;
  final String routeTo;
  final int distanceKm;
  final Color accent;
  final bool liked;

  const _Post({
    required this.id,
    required this.author,
    required this.handle,
    required this.timeAgo,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.routeFrom,
    required this.routeTo,
    required this.distanceKm,
    required this.accent,
    required this.liked,
  });

  _Post copyWith({int? likes, bool? liked}) => _Post(
        id: id,
        author: author,
        handle: handle,
        timeAgo: timeAgo,
        caption: caption,
        likes: likes ?? this.likes,
        comments: comments,
        routeFrom: routeFrom,
        routeTo: routeTo,
        distanceKm: distanceKm,
        accent: accent,
        liked: liked ?? this.liked,
      );
}