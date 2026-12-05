import 'package:flutter/material.dart';
import 'package:hand_proj/features/home/presentation/widgets/home_app_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              HomeAppBar(),
              // HomeIntroSection(),
              // HomeMapCard(),
              // HomeStatisticsCard(),
              // HomeProjectsSection(),
              // HomeStoriesReportsButtons(),
              // HomeSocialPostsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
