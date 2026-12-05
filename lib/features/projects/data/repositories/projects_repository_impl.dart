import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../../domain/entities/project_detail_entity.dart';
import '../../domain/entities/projects_page_entity.dart';
import '../../domain/repositories/projects_repository.dart';
import '../datasources/projects_remote_data_source.dart';

class ProjectsRepositoryImpl implements ProjectsRepository {
  final ProjectsRemoteDataSource remoteDataSource;

  ProjectsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProjectsPageEntity> getProjects({
    required String language,
    ProjectStatus? status,
    int page = 1,
  }) {
    return remoteDataSource.getProjects(
      language: language,
      status: status,
      page: page,
    );
  }

  @override
  Future<ProjectDetailEntity> getProjectDetails({
    required int id,
    required String language,
  }) async {
    final model = await remoteDataSource.getProjectDetails(
      id: id,
      language: language,
    );
    return model.toEntity();
  }
}
