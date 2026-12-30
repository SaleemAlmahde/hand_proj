import 'package:hand_proj/features/home/domain/entities/social_post_entity.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_section_header.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

class HomeSocialPostsSection extends StatelessWidget {
  final List<SocialPostEntity> posts;
  final ValueChanged<SocialPostEntity> onPostTap;

  const HomeSocialPostsSection({
    super.key,
    required this.posts,
    required this.onPostTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeSectionHeader(title: l10n.socialPosts, padding: EdgeInsets.zero),
          const SizedBox(height: 12),
          if (posts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  isRtl
                      ? 'لا توجد منشورات حالياً'
                      : 'No posts available right now',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < posts.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _SocialPostCard(post: posts[i], onTap: () => onPostTap(posts[i])),
            ],
        ],
      ),
    );
  }
}

class _SocialPostCard extends StatelessWidget {
  final SocialPostEntity post;
  final VoidCallback onTap;

  const _SocialPostCard({required this.post, required this.onTap});

  IconData _platformIcon(String platform) {
    switch (platform.trim().toLowerCase()) {
      case 'facebook':
      case 'fb':
        return Icons.facebook_outlined;
      case 'instagram':
      case 'ig':
        return Icons.camera_alt_outlined;
      case 'youtube':
      case 'yt':
        return Icons.play_circle_outline_rounded;
      case 'tiktok':
        return Icons.tiktok_outlined;
      case 'telegram':
        return Icons.telegram_outlined;
      case 'x':
      case 'twitter':
        return Icons.close_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final title = (post.title?.trim().isNotEmpty ?? false)
        ? post.title!.trim()
        : (isRtl ? 'منشور جديد' : 'New post');
    final formattedDate = DateFormat('yyyy-MM-dd').format(post.publishedAt);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.7)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _platformIcon(post.platform),
                    size: 22,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formattedDate,
                        maxLines: 1,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
