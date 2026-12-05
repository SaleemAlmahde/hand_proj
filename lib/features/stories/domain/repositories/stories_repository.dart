import '../entities/story_card_entity.dart';
import '../entities/story_detail_entity.dart';

abstract class StoriesRepository {
  Future<List<StoryCardEntity>> getStories({
    required String language,
    int page = 1,
  });

  Future<StoryDetailEntity> getStoryDetails({
    required int id,
    required String language,
  });
}
