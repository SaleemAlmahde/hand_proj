import 'package:flutter/material.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_app_bar.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_intro_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_map_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_projects_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_social_posts_section.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_statistics_card.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_stories_reports_buttons.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            HomeAppBar(),
            HomeIntroSection(),
            HomeMapCard(),
            HomeStatisticsCard(),
            HomeProjectsSection(),
            HomeStoriesReportsButtons(),
            HomeSocialPostsSection(),
          ],
        ),
      ),
    );
  }
}
