
import '../models/project_location_model.dart';
import '../models/project_summary_model.dart';

class MapMockDataSource {
  Future<List<ProjectLocationModel>> getLocations({
    required String language,
  }) async {
    return [
      ProjectLocationModel(
        id: 1,
        name: language == 'ar' ? 'حمص - الوعر' : 'Homs - Al-Waer',
        latitude: 34.7425,
        longitude: 36.6907,
        project: const ProjectSummaryModel(
          id: 101,
          title: 'مشروع دعم الأسر',
        ),
      ),
      ProjectLocationModel(
        id: 2,
        name: language == 'ar' ? 'حمص - كرم الشامي' : 'Homs - Karm Al-Shami',
        latitude: 34.7365,
        longitude: 36.7180,
        project: const ProjectSummaryModel(
          id: 102,
          title: 'مشروع ترميم المنازل',
        ),
      ),
      ProjectLocationModel(
        id: 3,
        name: language == 'ar' ? 'حمص - الإنشاءات' : 'Homs - Al-Inshaat',
        latitude: 34.7215,
        longitude: 36.7130,
        project: const ProjectSummaryModel(
          id: 103,
          title: 'مشروع دعم التعليم',
        ),
      ),
    ];
  }

  Future<ProjectSummaryModel> getProjectSummary({
    required int projectId,
    required String language,
  }) async {
    final projects = {
      101: 'مشروع دعم الأسر',
      102: 'مشروع ترميم المنازل',
      103: 'مشروع دعم التعليم',
    };

    final title = projects[projectId];

    if (title == null) {
      throw Exception('Project not found: $projectId');
    }

    return ProjectSummaryModel(
      id: projectId,
      title: title,
    );
  }
}
