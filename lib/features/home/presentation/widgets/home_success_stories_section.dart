import 'package:go_router/go_router.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// TODO: احذف هذا الكلاس عند ربط الـ API واستبدله بـ StoryEntity الحقيقي.
class MockSuccessStory {
  final int id;
  final String titleAr;
  final String titleEn;
  final String imageUrl;

  const MockSuccessStory({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.imageUrl,
  });
}

/// TODO: احذف هذه القائمة المؤقتة عند وصول البيانات من الـ API.
const List<MockSuccessStory> _mockSuccessStories = [
  MockSuccessStory(
    id: 1,
    titleAr: 'رعاية تعيد الأمل',
    titleEn: 'Care That Restores Hope',
    imageUrl:
        'https://images.unsplash.com/photo-1584515933487-779824d29309?w=600',
  ),
  MockSuccessStory(
    id: 2,
    titleAr: 'عودة لمقاعد الدراسة',
    titleEn: 'Back to the Classroom',
    imageUrl:
        'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=600',
  ),
  MockSuccessStory(
    id: 3,
    titleAr: 'مياه نظيفة لكل منزل',
    titleEn: 'Clean Water for Every Home',
    imageUrl:
        'https://images.unsplash.com/photo-1541544537156-7627a7a4aa1c?w=600',
  ),
  MockSuccessStory(
    id: 4,
    titleAr: 'دفء الشتاء للأسر النازحة',
    titleEn: 'Winter Warmth for Families',
    imageUrl:
        'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?w=600',
  ),
  MockSuccessStory(
    id: 5,
    titleAr: 'بداية جديدة بعد التعافي',
    titleEn: 'A Fresh Start After Recovery',
    imageUrl:
        'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=600',
  ),
];

class HomeSuccessStoriesSection extends StatelessWidget {
  final List<MockSuccessStory> stories;
  final VoidCallback? onViewAll;
  final ValueChanged<MockSuccessStory>? onStoryTap;

  const HomeSuccessStoriesSection({
    super.key,
    this.stories = _mockSuccessStories,
    this.onViewAll,
    this.onStoryTap,
  });

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    // عرض متجاوب يُظهر بطاقتين + طرف البطاقة الثالثة كما في التصميم
    final cardWidth = (MediaQuery.sizeOf(context).width * 0.43).clamp(
      155.0,
      185.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.successStories,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onViewAll ?? () => context.push('/home/stories'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        // استبدلها بـ l10n.viewAll بعد إضافتها لملفات الترجمة
                        isRtl ? 'عرض الكل' : 'View all',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: stories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final story = stories[index];

              return SizedBox(
                width: cardWidth,
                child: _SuccessStoryCard(
                  title: isRtl ? story.titleAr : story.titleEn,
                  imageUrl: story.imageUrl,
                  onTap: () {
                    if (onStoryTap != null) {
                      onStoryTap!(story);
                    } else {
                      // TODO: عدّل المسار لصفحة تفاصيل القصة عند ربط الـ API
                      // مثلاً: context.push('/home/stories/${story.id}');
                      context.push('/home/stories');
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SuccessStoryCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final VoidCallback onTap;

  const _SuccessStoryCard({
    required this.title,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.08),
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
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 112,
                child: _StoryImage(imageUrl: imageUrl),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryImage extends StatelessWidget {
  final String imageUrl;

  const _StoryImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ColoredBox(
          color: colors.surfaceContainerLow,
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.secondaryContainer,
              colors.surfaceContainerLow,
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.photo_outlined,
            size: 28,
            color: colors.primary.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}
