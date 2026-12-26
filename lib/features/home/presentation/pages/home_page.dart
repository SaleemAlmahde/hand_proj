import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:hand_proj/core/widgets/app_network_image.dart';


import '../../../../core/refresh/app_refresh_indicator.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    return SafeArea(
      bottom: false,
      child: Scaffold(
        appBar: const PageAppBar(),
        body: homeAsync.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text('Error: $error')),
          data: (homeData) {
            return AppRefreshIndicator(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      HomeIntroSection(
                        imagePath: homeData.organization?.heroImageUrl ?? '',
                      ),
                      const SizedBox(height: 14),
                      HomeMapCard(locations: homeData.latestProjectLocations),
                      const SizedBox(height: 14),
                      HomeStatisticsCard(indicators: homeData.indicators),
                      const SizedBox(height: 16),
                      HomeProjectsSection(projects: homeData.latestProjects),
                      const SizedBox(height: 8),
                      HomeSuccessStoriesSection(stories: homeData.successStories,),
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
                      ImageSystemTestCases(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}













class ImageSystemTestCases extends StatelessWidget {
  const ImageSystemTestCases({super.key});

  // روابط تجريبية تدعم CORS (تعمل على كروم والموبايل)
static const _validUrl1 =
    'https://dummyimage.com/800x500/167279/ffffff.png&text=Project+1';
static const _validUrl2 =
    'https://dummyimage.com/800x500/00cbc4/167279.png&text=Project+2';
static const _validPortrait =
    'https://dummyimage.com/600x800/b9d435/167279.png&text=Portrait';
static const _validUrl3 =
    'https://dummyimage.com/800x400/167279/ffffff.png&text=Reduce+Motion';
static const _brokenUrl = 'https://invalid.example.com/not-found.jpg';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. صورة ناجحة مع معاينة وإعادة محاولة (مثل غلاف صفحة التفاصيل)
        const _TestTitle('1. صورة ناجحة + معاينة (اضغط للتكبير)'),
        const AppNetworkImage(
          imageUrl: _validUrl1,
          width: double.infinity,
          height: 190,
          borderRadius: BorderRadius.all(Radius.circular(14)),
          kind: ImageKind.project,
          enablePreview: true,
          retryable: true,
          semanticLabel: 'صورة اختبار ناجحة قابلة للتكبير',
        ),

        // 2. صورة داخل كارد قابل للضغط (يجب أن ينفّذ ضغطة الكارد ولا يفتح المعاينة)
        const _TestTitle('2. داخل Card قابل للضغط (بلا معاينة)'),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('تم الضغط على الكارد بنجاح')),
                );
            },
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppNetworkImage(
                  imageUrl: _validUrl2,
                  aspectRatio: 16 / 9,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                  kind: ImageKind.project,
                  enablePreview: false,
                ),
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('اضغط على الصورة: يجب أن يظهر SnackBar الكارد'),
                ),
              ],
            ),
          ),
        ),

        // 3. رابط فارغ (null / '' / مسافات) بجميع أنواع ImageKind
        const _TestTitle('3. رابط فارغ — أنواع ImageKind الأربعة'),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _KindSample(
              label: 'generic',
              child: AppNetworkImage(
                imageUrl: null,
                width: 68,
                height: 68,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                kind: ImageKind.generic,
              ),
            ),
            _KindSample(
              label: 'project',
              child: AppNetworkImage(
                imageUrl: '',
                width: 68,
                height: 68,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                kind: ImageKind.project,
              ),
            ),
            _KindSample(
              label: 'story',
              child: AppNetworkImage(
                imageUrl: '   ',
                width: 68,
                height: 68,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                kind: ImageKind.story,
              ),
            ),
            _KindSample(
              label: 'orphan',
              child: AppNetworkImage(
                imageUrl: null,
                width: 68,
                height: 68,
                borderRadius: BorderRadius.all(Radius.circular(999)),
                kind: ImageKind.orphan,
              ),
            ),
          ],
        ),

        // 4. رابط معطوب بدون إعادة محاولة (الشعار فقط)
        const _TestTitle('4. رابط معطوب — بدون إعادة محاولة'),
        const AppNetworkImage(
          imageUrl: _brokenUrl,
          width: double.infinity,
          height: 120,
          borderRadius: BorderRadius.all(Radius.circular(12)),
          retryable: false,
        ),

        // 5. رابط معطوب مع إعادة محاولة (حجم عادي + حجم مضغوط)
        const _TestTitle('5. رابط معطوب — مع إعادة محاولة (عادي ومضغوط)'),
        const Row(
          children: [
            Expanded(
              child: AppNetworkImage(
                imageUrl: _brokenUrl,
                height: 140,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                retryable: true,
              ),
            ),
            SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: AppNetworkImage(
                imageUrl: _brokenUrl,
                height: 70,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                retryable: true,
              ),
            ),
          ],
        ),

        // 6. داخل Row أفقي بدون عرض صريح (للتأكد من عدم حدوث خطأ double.infinity)
        const _TestTitle('6. داخل Row بدون width (فحص double.infinity)'),
        const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppNetworkImage(
                imageUrl: _validUrl1,
                height: 80,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              SizedBox(width: 10),
              // الأفضل عملياً: تمرير aspectRatio لتثبيت العرض أثناء التحميل
              AppNetworkImage(
                imageUrl: _validUrl2,
                height: 80,
                aspectRatio: 4 / 3,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ],
          ),
        ),

        // 7. صورة دائرية مع alignment لصور الأشخاص
        const _TestTitle('7. صورة دائرية + Alignment للأعلى'),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppNetworkImage(
            imageUrl: _validPortrait,
            width: 72,
            height: 72,
            alignment: Alignment(0, -0.35),
            borderRadius: BorderRadius.all(Radius.circular(999)),
            kind: ImageKind.orphan,
            enablePreview: true,
          ),
        ),

        // 8. تفعيل تقليل الحركة (يوقف Shimmer المتحرك وFade-in محلياً)
        const _TestTitle('8. تقليل الحركة (disableAnimations: true)'),
        MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: const AppNetworkImage(
            imageUrl: _validUrl3,
            width: double.infinity,
            height: 110,
            borderRadius: BorderRadius.all(Radius.circular(12)),
            enablePreview: true,
          ),
        ),

        // 9. اختبار Hero بين صفحتين (خارج AppImageViewer)
        const _TestTitle('9. اختبار انتقال Hero إلى صفحة تفاصيل'),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => const _HeroTestDetailsPage(
                  imageUrl: _validUrl1,
                  heroTag: 'test-hero-project-1',
                ),
              ),
            );
          },
          child: const AppNetworkImage(
            imageUrl: _validUrl1,
            width: double.infinity,
            height: 120,
            borderRadius: BorderRadius.all(Radius.circular(12)),
            heroTag: 'test-hero-project-1',
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _TestTitle extends StatelessWidget {
  const _TestTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _KindSample extends StatelessWidget {
  const _KindSample({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _HeroTestDetailsPage extends StatelessWidget {
  const _HeroTestDetailsPage({
    required this.imageUrl,
    required this.heroTag,
  });

  final String imageUrl;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hero Test')),
      body: AppNetworkImage(
        imageUrl: imageUrl,
        width: double.infinity,
        height: 280,
        heroTag: heroTag,
        enablePreview: true,
        retryable: true,
      ),
    );
  }
}
