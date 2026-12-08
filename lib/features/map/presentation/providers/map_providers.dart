import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/features/map/data/datasources/map_mock_data_source.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../data/repositories/map_repository_impl.dart';
import '../../domain/entities/project_location_entity.dart';
import '../../domain/entities/project_summary_entity.dart';
import '../../domain/repositories/map_repository.dart';

// final mapRemoteDataSourceProvider = Provider<MapRemoteDataSource>((ref) {
//   return MapRemoteDataSource(ref.watch(dioProvider));
// });

// final mapRepositoryProvider = Provider<MapRepository>((ref) {
//   return MapRepositoryImpl(
//     remoteDataSource: ref.watch(mapRemoteDataSourceProvider),
//   );
// });

final mapMockDataSourceProvider = Provider<MapMockDataSource>((ref) {
  return MapMockDataSource();
});

final mapRepositoryProvider = Provider<MapRepository>((ref) {
  return MapRepositoryImpl(
    dataSource: ref.watch(mapMockDataSourceProvider),
  );
});

final mapLocationsProvider =
    FutureProvider<List<ProjectLocationEntity>>((ref) {
  final language = ref.watch(localeProvider).languageCode;
  return ref.watch(mapRepositoryProvider).getLocations(language: language);
});

class SelectedMapLocationNotifier
    extends Notifier<({int projectId, int locationId})?> {
  @override
  ({int projectId, int locationId})? build() => null;

  void select({required int projectId, required int locationId}) {
    state = (projectId: projectId, locationId: locationId);
  }

  void clear() {
    state = null;
  }
}

final selectedMapLocationProvider = NotifierProvider<
    SelectedMapLocationNotifier, ({int projectId, int locationId})?>(
  SelectedMapLocationNotifier.new,
);

final projectSummaryProvider =
    FutureProvider.family<ProjectSummaryEntity, int>((ref, projectId) {
  final language = ref.watch(localeProvider).languageCode;
  return ref.watch(mapRepositoryProvider).getProjectSummary(
        projectId: projectId,
        language: language,
      );
});
