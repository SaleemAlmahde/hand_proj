import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/home/presentation/providers/home_providers.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_intro_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_map_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_projects_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_social_posts_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_statistics_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_success_stories_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/refresh/app_refresh_indicator.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return SafeArea(
      bottom: false,
      child: Scaffold(
        appBar: const PageAppBar(),
        body: AppRefreshIndicator(
          child: homeAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          24,
                          24,
                          24,
                          100,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 48,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isAr
                                    ? 'تعذّر تحميل الصفحة الرئيسية'
                                    : 'Failed to load the home page',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isAr
                                    ? 'تحقق من اتصال الإنترنت ثم اسحب للأسفل أو أعد المحاولة.'
                                    : 'Check your internet connection, then pull down or try again.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              FilledButton(
                                onPressed: () =>
                                    ref.invalidate(homeDataProvider),
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.primary,
                                  foregroundColor: colors.onPrimary,
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                ),
                                child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            data: (homeData) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 96,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      HomeIntroSection(
                        imagePath: homeData.organization?.heroImageUrl ?? '',
                      ),
                      const SizedBox(height: 22),
                      HomeMapCard(locations: homeData.latestProjectLocations),
                      const SizedBox(height: 28),
                      HomeStatisticsCard(
                        indicators: homeData.indicators,
                        onReportsTap: () => context.push('/home/reports'),
                      ),
                      if (homeData.latestProjects.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        HomeProjectsSection(projects: homeData.latestProjects),
                      ],
                      if (homeData.successStories.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        HomeSuccessStoriesSection(
                          stories: homeData.successStories,
                        ),
                      ],
                      const SizedBox(height: 28),
                      HomeSocialPostsSection(
                        posts: homeData.socialPosts,
                        onPostTap: (post) async {
                          final uri = Uri.tryParse(post.url);

                          if (uri != null && await canLaunchUrl(uri)) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
