
import 'package:hand_proj/features/home/data/models/home_model.dart';
import 'package:hand_proj/features/home/data/models/indicator_model.dart';
import 'package:hand_proj/features/home/data/models/map_marker_model.dart';
import 'package:hand_proj/features/home/data/models/organization_model.dart';
import 'package:hand_proj/features/home/data/models/project_card_model.dart';
import 'package:hand_proj/features/home/data/models/social_post_model.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

class HomeMockDataSource {
  Future<HomeModel> getHomeData({
    required String language,
  }) async {
    final isArabic = language == 'ar';

    // Organization
    final organization = OrganizationModel(
      about: isArabic
          ? 'مساعدات انسانية'
          : 'Hand in Hand for Relief and Development is a humanitarian organization working to support people in need and promote sustainable development.',
      heroImageUrl: 'https://placehold.co/1200x600/png?text=HIHFAD',
    );

    // Map Locations
    final latestProjectLocations = [
      const MapMarkerModel(
        id: 1,
        latitude: 34.7324,
        longitude: 36.7137,
      ),
      const MapMarkerModel(
        id: 1,
        latitude: 34.7310,
        longitude: 36.7120,
      ),
      const MapMarkerModel(
        id: 1,
        latitude: 34.7321,
        longitude: 36.7145,
      ),
    ];

    // Indicators
    final indicators = [
      IndicatorModel(
        id: 1,
        label: isArabic ? 'عدد المستفيدين' : 'Beneficiaries',
        value: 15000,
      ),
      IndicatorModel(
        id: 2,
        label: isArabic ? 'عدد المشاريع' : 'Projects',
        value: 45,
      ),
      IndicatorModel(
        id: 3,
        label: isArabic ? 'عدد المنشآت' : 'Facilities',
        value: 120,
      ),
      IndicatorModel(
        id: 4,
        label: isArabic ? 'عدد الزيارات' : 'Visits',
        value: 32000,
      ),
    ];

    // Latest Projects
    final latestProjects = [
      ProjectCardModel(
        id: 1,
        title: isArabic
            ? 'مشروع دعم الأسر المحتاجة'
            : 'Supporting Needy Families',
        status: ProjectStatus.ongoing,
        coverImageUrl: 'https://placehold.co/600x400/png?text=Project+1',
      ),
      ProjectCardModel(
        id: 2,
        title: isArabic
            ? 'مشروع ترميم المدارس'
            : 'School Renovation Project',
        status: ProjectStatus.completed,
        coverImageUrl: 'https://placehold.co/600x400/png?text=Project+2',
      ),
      ProjectCardModel(
        id: 3,
        title: isArabic
            ? 'الحملة الشتوية'
            : 'Winter Campaign',
        status: ProjectStatus.seasonal,
        coverImageUrl: 'https://placehold.co/600x400/png?text=Project+3',
      ),
      ProjectCardModel(
        id: 4,
        title: isArabic
            ? 'مشروع تأمين المياه'
            : 'Water Supply Project',
        status: ProjectStatus.ongoing,
        coverImageUrl: 'https://placehold.co/600x400/png?text=Project+4',
      ),
    ];

    // Social Posts
    final socialPosts = [
      SocialPostModel(
        id: 1,
        platform: 'Facebook',
        title: isArabic
            ? 'جانب من أنشطة المنظمة الإنسانية'
            : 'Highlights from our humanitarian activities',
        url: 'https://www.facebook.com/',
        publishedAt: DateTime.utc(2026, 11, 20),
      ),
      SocialPostModel(
        id: 2,
        platform: 'Instagram',
        title: isArabic
            ? 'معاً نحو مستقبل أفضل'
            : 'Together towards a better future',
        url: 'https://www.instagram.com/',
        publishedAt: DateTime.utc(2026, 11, 25),
      ),
      SocialPostModel(
        id: 3,
        platform: 'Facebook',
        title: isArabic
            ? 'آخر أخبار ومشاريع المنظمة'
            : 'Latest organization news and projects',
        url: 'https://www.facebook.com/',
        publishedAt: DateTime.utc(2026, 12, 1),
      ),
    ];

    return HomeModel(
      organization: organization,
      latestProjectLocations: latestProjectLocations,
      indicators: indicators,
      latestProjects: latestProjects,
      socialPosts: socialPosts,
    );
  }
}
