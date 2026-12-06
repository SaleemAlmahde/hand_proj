import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/features/home/data/datasources/home_mock_data_source.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/get_home_data_usecase.dart';

final homeMockDataSourceProvider = Provider<HomeMockDataSource>((ref) {
  return HomeMockDataSource();
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    dataSource: ref.watch(homeMockDataSourceProvider),
  );
});

final getHomeDataUseCaseProvider = Provider<GetHomeDataUseCase>((ref) {
  return GetHomeDataUseCase(ref.watch(homeRepositoryProvider));
});

final homeDataProvider = FutureProvider<HomeEntity>((ref) {
  final language = ref.watch(localeProvider).languageCode;

  return ref.watch(getHomeDataUseCaseProvider)(language: language);
});

// final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
//   return HomeRemoteDataSource(ref.watch(dioProvider));
// });

// final homeRepositoryProvider = Provider<HomeRepository>((ref) {
//   return HomeRepositoryImpl(
//     remoteDataSource: ref.watch(homeRemoteDataSourceProvider),
//   );
// });

// final getHomeDataUseCaseProvider = Provider<GetHomeDataUseCase>((ref) {
//   return GetHomeDataUseCase(ref.watch(homeRepositoryProvider));
// });

// final homeDataProvider = FutureProvider<HomeEntity>((ref) {
//   final language = ref.watch(localeProvider).languageCode;
//   return ref.watch(getHomeDataUseCaseProvider)(language: language);
// });
