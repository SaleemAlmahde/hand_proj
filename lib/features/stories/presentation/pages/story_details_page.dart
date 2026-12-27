import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/refresh/app_refresh_indicator.dart';
import '../../../../core/widgets/header_parts.dart';
import '../providers/stories_providers.dart';

class StoryDetailsPage extends ConsumerWidget {
  final int storyId;
  final String? heroTag;
  final String? initialImageUrl;

  const StoryDetailsPage({
    super.key,
    required this.storyId,
    this.heroTag,
    this.initialImageUrl,
  });

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final storyAsync = ref.watch(storyDetailsProvider(storyId));
    final trimmedInitial = initialImageUrl?.trim();
    final hasInitialHero =
        heroTag != null && trimmedInitial != null && trimmedInitial.isNotEmpty;

    final currentStory = storyAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: (value) => value,
      loading: () => null,
      error: (_, _) => null,
    );

    Widget buildError() => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isAr
                  ? 'تعذّر تحميل تفاصيل القصة'
                  : 'Failed to load story details',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(storyDetailsProvider(storyId)),
              child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFA),
      body: SafeArea(
        child: Column(
          children: [
            _DetailsHeader(
              isAr: isAr,
              onToggleLanguage: () {
                ref.read(localeProvider.notifier).toggleLocale();
              },
            ),
            if (currentStory == null && !hasInitialHero)
              Expanded(
                child: storyAsync.when(
                  skipLoadingOnReload: true,
                  skipLoadingOnRefresh: true,
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: _turquoise),
                  ),
                  error: (_, _) => buildError(),
                  data: (_) => const SizedBox.shrink(),
                ),
              )
            else
              Expanded(
                child: AppRefreshIndicator(
                  child: SingleChildScrollView(
                    physics: currentStory != null
                        ? const AlwaysScrollableScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // صورة الغلاف ثابتة في مكانها لا تُهدم عند وصول البيانات
                        AppNetworkImage(
                          imageUrl: currentStory != null
                              ? currentStory.imageUrl
                              : trimmedInitial,
                          height: 220,
                          borderRadius: BorderRadius.circular(14),
                          kind: ImageKind.story,
                          enablePreview: true,
                          retryable: true,
                          heroTag: heroTag,
                          semanticLabel:
                              currentStory?.title ??
                              (isAr ? 'قصة نجاح' : 'Success Story'),
                        ),
                        storyAsync.when(
                          skipLoadingOnReload: true,
                          skipLoadingOnRefresh: true,
                          loading: () => const Padding(
                            padding: EdgeInsets.only(top: 64),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: _turquoise,
                              ),
                            ),
                          ),
                          error: (_, _) => Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: buildError(),
                          ),
                          data: (story) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 18),
                              Text(
                                story.title ??
                                    (isAr ? 'قصة نجاح' : 'Success Story'),
                                style: const TextStyle(
                                  color: _darkTeal,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                story.body ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF2D3A45),
                                  fontSize: 15,
                                  height: 1.8,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFE3EEEE),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _darkTeal.withValues(alpha: 0.06),
                                      offset: const Offset(0, 8),
                                      blurRadius: 24,
                                      spreadRadius: -6,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      isAr
                                          ? 'كن جزءاً من القصة'
                                          : 'Be Part of the Story',
                                      style: const TextStyle(
                                        color: _darkTeal,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isAr
                                          ? 'مساهمتك تصنع فرقاً مستداماً في حياة أسر أخرى تنتظر الأمل.'
                                          : 'Your contribution makes a lasting difference in the lives of families waiting for hope.',
                                      style: const TextStyle(
                                        color: Color(0xFF59797B),
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () => context.go('/donations'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _darkTeal,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text(
                                        isAr ? 'تبرع الآن' : 'Donate Now',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  final bool isAr;
  final VoidCallback onToggleLanguage;

  const _DetailsHeader({required this.isAr, required this.onToggleLanguage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: StoryDetailsPage._darkTeal,
          ),
          Text(
            isAr ? 'قصة نجاح' : 'Success Story',
            style: const TextStyle(
              color: StoryDetailsPage._darkTeal,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const HeaderLanguagePill(),
          const SizedBox(width: 6),
          const Icon(
            Icons.person_outline,
            color: StoryDetailsPage._darkTeal,
            size: 24,
          ),
        ],
      ),
    );
  }
}
