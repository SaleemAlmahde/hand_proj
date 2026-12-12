import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/stories_remote_data_source.dart';
import '../../data/repositories/stories_repository_impl.dart';
import '../../domain/entities/story_card_entity.dart';
import '../../domain/entities/story_detail_entity.dart';
import '../../domain/repositories/stories_repository.dart';
import '../../../../core/refresh/app_refresh.dart';

final storiesRemoteDataSourceProvider = Provider<StoriesRemoteDataSource>((
  ref,
) {
  return StoriesRemoteDataSource(ref.watch(dioProvider));
});

final storiesRepositoryProvider = Provider<StoriesRepository>((ref) {
  return StoriesRepositoryImpl(
    remoteDataSource: ref.watch(storiesRemoteDataSourceProvider),
  );
});

final storiesListProvider = FutureProvider<List<StoryCardEntity>>((ref) {
  ref.watch(appRefreshProvider);

  final language = ref.watch(localeProvider).languageCode;

  return ref
      .read(appRefreshProvider.notifier)
      .track(
        ref.watch(storiesRepositoryProvider).getStories(language: language),
      );
});

final storyDetailsProvider = FutureProvider.family<StoryDetailEntity, int>((
  ref,
  storyId,
) {
  ref.watch(appRefreshProvider);

  final language = ref.watch(localeProvider).languageCode;

  return ref
      .read(appRefreshProvider.notifier)
      .track(
        ref
            .watch(storiesRepositoryProvider)
            .getStoryDetails(id: storyId, language: language),
      );
});
