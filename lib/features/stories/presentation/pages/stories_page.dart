import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/header_parts.dart';
import '../../domain/entities/story_card_entity.dart';
import '../providers/stories_providers.dart';

class StoriesPage extends ConsumerStatefulWidget {
  const StoriesPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);
  static const Color _surface = Color(0xFFF7FAFA);

  @override
  ConsumerState<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends ConsumerState<StoriesPage> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.64);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openStory(StoryCardEntity story) {
    context.push(
      '/home/stories/${story.id}',
      extra: {
        'heroTag': 'stories-story-${story.id}',
        'imageUrl': story.imageUrl,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final storiesAsync = ref.watch(storiesListProvider);

    return Scaffold(
      backgroundColor: StoriesPage._surface,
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
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                isAr ? 'قصص النجاح' : 'Success Stories',
                style: const TextStyle(
                  color: StoriesPage._darkTeal,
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
                  child: CircularProgressIndicator(
                    color: StoriesPage._turquoise,
                  ),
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
                  if (stories.isEmpty) {
                    return Center(
                      child: Text(
                        isAr
                            ? 'لا توجد قصص نجاح حالياً'
                            : 'No success stories yet',
                        style: const TextStyle(
                          color: StoriesPage._darkTeal,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  final safeIndex = _currentIndex.clamp(0, stories.length - 1);
                  final activeStory = stories[safeIndex];

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Interactive Coverflow Carousel
                      SizedBox(
                        height: 360,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: stories.length,
                          onPageChanged: (index) {
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final story = stories[index];
                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                double pageOffset = 0;
                                if (_pageController.position.haveDimensions) {
                                  pageOffset =
                                      (_pageController.page ??
                                          _currentIndex.toDouble()) -
                                      index;
                                } else {
                                  pageOffset = (_currentIndex - index)
                                      .toDouble();
                                }
                                final absOffset = pageOffset.abs();
                                final scale = (1 - (absOffset * 0.16)).clamp(
                                  0.78,
                                  1.0,
                                );
                                final opacity = (1 - (absOffset * 0.35)).clamp(
                                  0.45,
                                  1.0,
                                );
                                final tilt = pageOffset.clamp(-1.0, 1.0) * 0.08;

                                return Center(
                                  child: Opacity(
                                    opacity: opacity,
                                    child: Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.001)
                                        ..rotateY(tilt)
                                        ..scaleByDouble(scale, scale, 1.0, 1.0),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: _CoverflowStoryCard(
                                story: story,
                                isActive: index == safeIndex,
                                heroTag: 'stories-story-${story.id}',
                                onTap: () {
                                  if (index == safeIndex) {
                                    _openStory(story);
                                  } else {
                                    _pageController.animateToPage(
                                      index,
                                      duration: const Duration(
                                        milliseconds: 320,
                                      ),
                                      curve: Curves.easeOutCubic,
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Selected Story Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          activeStory.title ??
                              (isAr ? 'قصة نجاح' : 'Success Story'),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: StoriesPage._darkTeal,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Primary CTA Button
                      ElevatedButton(
                        onPressed: () => _openStory(activeStory),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: StoriesPage._darkTeal,
                          foregroundColor: Colors.white,
                          elevation: 6,
                          shadowColor: StoriesPage._darkTeal.withValues(
                            alpha: 0.28,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 14,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          isAr ? 'اقرأ القصة' : 'Read Story',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Pagination Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          math.min(stories.length, 10),
                          (index) {
                            final isSelected = index == safeIndex;
                            return GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: isSelected ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? StoriesPage._turquoise
                                      : const Color(0xFFD5E5E5),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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
          Image.asset(
            'assets/images/logo_turquoise_horizontal.png',
            height: 28,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          const HeaderLanguagePill(),
        ],
      ),
    );
  }
}

class _CoverflowStoryCard extends StatelessWidget {
  final StoryCardEntity story;
  final bool isActive;
  final String? heroTag;
  final VoidCallback onTap;

  const _CoverflowStoryCard({
    required this.story,
    required this.isActive,
    this.heroTag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 330,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: const Color(0xFFE3EEEE),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF167279).withValues(
                alpha: isActive ? 0.22 : 0.10,
              ),
              offset: const Offset(0, 14),
              blurRadius: isActive ? 28 : 16,
              spreadRadius: -6,
            ),
          ],
        ),
        child: AppNetworkImage(
          imageUrl: story.imageUrl,
          width: double.infinity,
          height: double.infinity,
          borderRadius: BorderRadius.circular(28),
          kind: ImageKind.story,
          heroTag: heroTag,
          semanticLabel: story.title,
        ),
      ),
    );
  }
}
