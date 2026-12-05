import 'package:hand_proj/features/home/data/models/home_model.dart';
import 'package:hand_proj/features/home/data/models/indicator_model.dart';
import 'package:hand_proj/features/home/data/models/map_marker_model.dart';
import 'package:hand_proj/features/home/data/models/organization_model.dart';
import 'package:hand_proj/features/home/data/models/project_card_model.dart';
import 'package:hand_proj/features/home/data/models/social_post_model.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

class HomeMockDataSource {
  Future<HomeModel> getHomeData() async {
    final organization = OrganizationModel(
      about:
          'منظمة إنسانية تعمل على تقديم الدعم والإغاثة '
          'للمحتاجين وتعزيز التنمية المستدامة.',
      heroImageUrl: 'https://example.com/hero.jpg',
    );

    final latestProjectLocations = [
      const MapMarkerModel(
        id: 1,
        latitude: 34.7324,
        longitude: 36.7137,
      ),
    ];

    final indicators = [
      IndicatorModel(id: 1, label: 'عدد المستفيدين', value: 15000),
      IndicatorModel(id: 2, label: 'عدد المشاريع', value: 45),
      IndicatorModel(id: 3, label: 'عدد المنشآت', value: 120),
    ];

    final latestProjects = [
      ProjectCardModel(
        id: 1,
        title: 'مشروع دعم الأسر المحتاجة',
        status: ProjectStatus.ongoing,
        coverImageUrl: 'https://example.com/project1.jpg',
      ),
      ProjectCardModel(
        id: 2,
        title: 'مشروع ترميم المدارس',
        status: ProjectStatus.completed,
        coverImageUrl: 'https://example.com/project2.jpg',
      ),
      ProjectCardModel(
        id: 3,
        title: 'مشروع الحملة الشتوية',
        status: ProjectStatus.seasonal,
        coverImageUrl: 'https://example.com/project3.jpg',
      ),
    ];

    final socialPosts = [
      SocialPostModel(
        id: 1,
        platform: 'Facebook',
        title: 'جانب من أنشطة المنظمة الإنسانية',
        url: 'https://facebook.com/example1',
        publishedAt: DateTime(2026, 11, 20),
      ),
      SocialPostModel(
        id: 2,
        platform: 'Instagram',
        title: 'معاً نحو مستقبل أفضل',
        url: 'https://instagram.com/example2',
        publishedAt: DateTime(2026, 11, 25),
      ),
      SocialPostModel(
        id: 3,
        platform: 'Facebook',
        title: 'آخر أخبار ومشاريع المنظمة',
        url: 'https://facebook.com/example3',
        publishedAt: DateTime(2026, 12, 1),
      ),
    ];

    final mockData = HomeModel(
      organization: organization,
      latestProjectLocations: latestProjectLocations,
      indicators: indicators,
      latestProjects: latestProjects,
      socialPosts: socialPosts,
    );

    return mockData;
  }
}
