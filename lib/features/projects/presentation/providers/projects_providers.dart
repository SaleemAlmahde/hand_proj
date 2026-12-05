import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/projects_remote_data_source.dart';
import '../../data/repositories/projects_repository_impl.dart';
import '../../domain/entities/project_detail_entity.dart';
import '../../domain/entities/projects_page_entity.dart';
import '../../domain/repositories/projects_repository.dart';

final projectsRemoteDataSourceProvider = Provider<ProjectsRemoteDataSource>((ref) {
  return ProjectsRemoteDataSource(ref.watch(dioProvider));
});

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  return ProjectsRepositoryImpl(
    remoteDataSource: ref.watch(projectsRemoteDataSourceProvider),
  );
});

class ProjectStatusFilterNotifier extends Notifier<ProjectStatus?> {
  @override
  ProjectStatus? build() => null;

  void select(ProjectStatus? status) {
    state = status;
  }
}

final projectStatusFilterProvider =
    NotifierProvider<ProjectStatusFilterNotifier, ProjectStatus?>(
  ProjectStatusFilterNotifier.new,
);

final projectsListProvider = FutureProvider<ProjectsPageEntity>((ref) {
  final language = ref.watch(localeProvider).languageCode;
  final status = ref.watch(projectStatusFilterProvider);

  return ref.watch(projectsRepositoryProvider).getProjects(
        language: language,
        status: status,
      );
});

final projectDetailsProvider =
    FutureProvider.family<ProjectDetailEntity, int>((ref, projectId) {
  final language = ref.watch(localeProvider).languageCode;

  return ref.watch(projectsRepositoryProvider).getProjectDetails(
        id: projectId,
        language: language,
      );
});
