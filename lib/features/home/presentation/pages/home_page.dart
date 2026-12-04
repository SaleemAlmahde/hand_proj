import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HomeAppBar(),
            // HomeIntroSection(),
            // HomeMapCard(),
            // HomeStatisticsCard(),
            // HomeProjectsSection(),
            // HomeStoriesReportsButtons(),
            // HomeSocialPostsSection(),
          ],
        ),
      ),
    );
  }
}
