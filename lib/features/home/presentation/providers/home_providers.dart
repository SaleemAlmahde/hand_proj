import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/get_home_data_usecase.dart';
import '../../../../core/refresh/app_refresh.dart';

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSource(ref.watch(dioProvider));
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    remoteDataSource: ref.watch(homeRemoteDataSourceProvider),
  );
});

final getHomeDataUseCaseProvider = Provider<GetHomeDataUseCase>((ref) {
  return GetHomeDataUseCase(ref.watch(homeRepositoryProvider));
});

final homeDataProvider = FutureProvider<HomeEntity>((ref) {
  ref.watch(appRefreshProvider);

  final language = ref.watch(localeProvider).languageCode;

  return ref
      .read(appRefreshProvider.notifier)
      .track(ref.watch(getHomeDataUseCaseProvider)(language: language));
});
