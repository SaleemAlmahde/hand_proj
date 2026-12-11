
import '../../domain/entities/project_location_entity.dart';
import '../../domain/entities/project_summary_entity.dart';
import '../../domain/repositories/map_repository.dart';
import '../datasources/map_remote_data_source.dart';

class MapRepositoryImpl implements MapRepository {
  final MapRemoteDataSource remoteDataSource;

  MapRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ProjectLocationEntity>> getLocations({
    required String language,
  }) async {
    final models = await remoteDataSource.getLocations(language: language);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ProjectSummaryEntity> getProjectSummary({
    required int projectId,
    required String language,
  }) async {
    final model = await remoteDataSource.getProjectSummary(
      projectId: projectId,
      language: language,
    );

    return model.toEntity();
  }
}












// import '../../domain/entities/project_location_entity.dart';
// import '../../domain/entities/project_summary_entity.dart';
// import '../../domain/repositories/map_repository.dart';
// import '../datasources/map_remote_data_source.dart';

// class MapRepositoryImpl implements MapRepository {
//   final MapRemoteDataSource remoteDataSource;

//   MapRepositoryImpl({required this.remoteDataSource});

//   @override
//   Future<List<ProjectLocationEntity>> getLocations({
//     required String language,
//   }) async {
//     final models = await remoteDataSource.getLocations(language: language);
//     return models.map((m) => m.toEntity()).toList();
//   }

//   @override
//   Future<ProjectSummaryEntity> getProjectSummary({
//     required int projectId,
//     required String language,
//   }) async {
//     final model = await remoteDataSource.getProjectSummary(
//       projectId: projectId,
//       language: language,
//     );
//     return model.toEntity();
//   }
// }
