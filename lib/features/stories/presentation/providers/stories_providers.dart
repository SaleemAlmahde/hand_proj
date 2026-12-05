import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../data/datasources/stories_mock_data_source.dart';
import '../../data/repositories/stories_repository_impl.dart';
import '../../domain/entities/story_card_entity.dart';
import '../../domain/entities/story_detail_entity.dart';
import '../../domain/repositories/stories_repository.dart';

final storiesMockDataSourceProvider = Provider<StoriesMockDataSource>((ref) {
  return StoriesMockDataSource();
});

final storiesRepositoryProvider = Provider<StoriesRepository>((ref) {
  return StoriesRepositoryImpl(
    mockDataSource: ref.watch(storiesMockDataSourceProvider),
  );
});

final storiesListProvider = FutureProvider<List<StoryCardEntity>>((ref) {
  final language = ref.watch(localeProvider).languageCode;
  return ref.watch(storiesRepositoryProvider).getStories(language: language);
});

final storyDetailsProvider =
    FutureProvider.family<StoryDetailEntity, int>((ref, storyId) {
  final language = ref.watch(localeProvider).languageCode;
  return ref.watch(storiesRepositoryProvider).getStoryDetails(
        id: storyId,
        language: language,
      );
});
