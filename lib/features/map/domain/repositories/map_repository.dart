import '../entities/project_location_entity.dart';
import '../entities/project_summary_entity.dart';

abstract class MapRepository {
  Future<List<ProjectLocationEntity>> getLocations({
    required String language,
  });

  Future<ProjectSummaryEntity> getProjectSummary({
    required int projectId,
    required String language,
  });
}
