
import 'package:hand_proj/features/home/domain/entities/social_post_entity.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

// استورد SocialPostEntity من مساره الصحيح في مشروعك.

const _titleColor = Color(0xFF1F2D3D);
const _mutedColor = Color(0xFF8A94A0);
const _borderColor = Color(0xFFE6EAEE);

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
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.socialPosts,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _titleColor,
            ),
          ),
          const SizedBox(height: 12),

          if (posts.isEmpty)
            const Text(
              'لا توجد منشورات حالياً',
              style: TextStyle(color: _mutedColor),
            )
          else
            for (var i = 0; i < posts.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),

              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onPostTap(posts[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderColor),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 80,
                          child: Text(
                            posts[i].platform,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _titleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            posts[i].title ?? 'منشور جديد',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: _titleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('d MMM yyyy').format(
                            posts[i].publishedAt,
                          ),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}
