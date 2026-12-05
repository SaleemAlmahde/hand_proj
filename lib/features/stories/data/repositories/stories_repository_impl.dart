import '../../domain/entities/story_card_entity.dart';
import '../../domain/entities/story_detail_entity.dart';
import '../../domain/repositories/stories_repository.dart';
import '../datasources/stories_mock_data_source.dart';
import '../datasources/stories_remote_data_source.dart';

class StoriesRepositoryImpl implements StoriesRepository {
  final StoriesRemoteDataSource? remoteDataSource;
  final StoriesMockDataSource? mockDataSource;

  StoriesRepositoryImpl({
    this.remoteDataSource,
    this.mockDataSource,
  }) : assert(remoteDataSource != null || mockDataSource != null);

  @override
  Future<List<StoryCardEntity>> getStories({
    required String language,
    int page = 1,
  }) async {
    if (remoteDataSource != null) {
      final models = await remoteDataSource!.getStories(
        language: language,
        page: page,
      );
      return models.map((m) => m.toEntity()).toList();
    }
    final models = await mockDataSource!.getStories(language: language);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<StoryDetailEntity> getStoryDetails({
    required int id,
    required String language,
  }) async {
    if (remoteDataSource != null) {
      final model = await remoteDataSource!.getStoryDetails(
        id: id,
        language: language,
      );
      return model.toEntity();
    }
    final model = await mockDataSource!.getStoryDetails(
      id: id,
      language: language,
    );
    return model.toEntity();
  }
}
