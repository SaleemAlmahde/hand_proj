import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/refresh/app_refresh_indicator.dart';
import '../providers/stories_providers.dart';

class StoryDetailsPage extends ConsumerWidget {
  final int storyId;

  const StoryDetailsPage({super.key, required this.storyId});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final storyAsync = ref.watch(storyDetailsProvider(storyId));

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
            Expanded(
              child: storyAsync.when(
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
                              ? 'تعذّر تحميل تفاصيل القصة'
                              : 'Failed to load story details',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () =>
                              ref.invalidate(storyDetailsProvider(storyId)),
                          child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (story) {
                  return AppRefreshIndicator(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                              height: 220,
                              child:
                                  story.imageUrl != null &&
                                      story.imageUrl!.isNotEmpty
                                  ? Image.network(
                                      story.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _imagePlaceholder(),
                                    )
                                  : _imagePlaceholder(),
                            ),
                          ),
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
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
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

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEAF6F6),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, size: 48, color: _turquoise),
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
          InkWell(
            onTap: onToggleLanguage,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                isAr ? 'EN | ع' : 'ع | EN',
                style: const TextStyle(
                  color: StoryDetailsPage._darkTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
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
