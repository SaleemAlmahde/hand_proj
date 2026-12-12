import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/home/presentation/providers/home_providers.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_intro_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_map_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_projects_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_social_posts_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_statistics_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_stories_reports_buttons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/refresh/app_refresh_indicator.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    return SafeArea(
      child: Scaffold(
        body: homeAsync.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text('Error: $error')),
          data: (homeData) {
            return AppRefreshIndicator(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    HomeAppBar(subtitle: homeData.organization?.about),
                    const SizedBox(height: 8),
                    HomeIntroSection(
                      imagePath: homeData.organization?.heroImageUrl ?? '',
                      caption: homeData.organization?.about ?? '',
                    ),
                    const SizedBox(height: 14),
                    HomeMapCard(locations: homeData.latestProjectLocations),
                    const SizedBox(height: 14),
                    HomeStatisticsCard(indicators: homeData.indicators),
                    const SizedBox(height: 16),
                    HomeProjectsSection(projects: homeData.latestProjects),
                    const SizedBox(height: 8),
                    HomeStoriesReportsButtons(),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
