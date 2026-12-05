import '../entities/project_locations_group_entity.dart';
import '../entities/project_summary_entity.dart';

abstract class MapRepository {
  Future<List<ProjectLocationsGroupEntity>> getLocations({
    required String language,
  });

  Future<ProjectSummaryEntity> getProjectSummary({
    required int projectId,
    required String language,
  });
}
