import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/refresh/app_refresh_indicator.dart';
import '../../domain/entities/story_card_entity.dart';
import '../providers/stories_providers.dart';

class StoriesPage extends ConsumerWidget {
  const StoriesPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final storiesAsync = ref.watch(storiesListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFA),
      body: SafeArea(
        child: Column(
          children: [
            _StoriesHeader(
              isAr: isAr,
              onToggleLanguage: () {
                ref.read(localeProvider.notifier).toggleLocale();
              },
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                isAr ? 'قصص النجاح' : 'Success Stories',
                style: const TextStyle(
                  color: _darkTeal,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: storiesAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const Center(
                  child: CircularProgressIndicator(color: _turquoise),
                ),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isAr
                              ? 'تعذّر تحميل قصص النجاح'
                              : 'Failed to load success stories',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(storiesListProvider),
                          child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                ),

                data: (stories) {
                  return AppRefreshIndicator(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: stories.isEmpty ? 1 : stories.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        if (stories.isEmpty) {
                          return SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.6,
                            child: Center(
                              child: Text(
                                isAr
                                    ? 'لا توجد قصص نجاح حالياً'
                                    : 'No success stories yet',
                              ),
                            ),
                          );
                        }

                        final story = stories[index];
                        return _StoryCard(
                          story: story,
                          isAr: isAr,
                          onTap: () {
                            context.push('/home/stories/${story.id}');
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoriesHeader extends StatelessWidget {
  final bool isAr;
  final VoidCallback onToggleLanguage;

  const _StoriesHeader({required this.isAr, required this.onToggleLanguage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: StoriesPage._darkTeal,
          ),
          const Text(
            'HiHFAD',
            style: TextStyle(
              color: StoriesPage._turquoise,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: onToggleLanguage,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                isAr ? 'EN | ع' : 'ع | EN',
                style: const TextStyle(
                  color: StoriesPage._darkTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.person_outline,
            color: StoriesPage._darkTeal,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  final StoryCardEntity story;
  final bool isAr;
  final VoidCallback onTap;

  const _StoryCard({
    required this.story,
    required this.isAr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E8EA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 160,
                child: story.imageUrl != null && story.imageUrl!.isNotEmpty
                    ? Image.network(
                        story.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        story.title ?? (isAr ? 'قصة نجاح' : 'Success Story'),
                        style: const TextStyle(
                          color: StoriesPage._darkTeal,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFF8A94A0)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEAF6F6),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 40,
        color: StoriesPage._turquoise,
      ),
    );
  }
}
