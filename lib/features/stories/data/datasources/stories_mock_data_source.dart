import '../models/story_card_model.dart';
import '../models/story_detail_model.dart';

class StoriesMockDataSource {
  Future<List<StoryCardModel>> getStories({required String language}) async {
    final isAr = language == 'ar';
    return [
      StoryCardModel(
        id: 1,
        title: isAr ? 'سارة وأسرتها' : 'Sara and Her Family',
        imageUrl: 'https://example.com/story1.jpg',
      ),
      StoryCardModel(
        id: 2,
        title: isAr ? 'إسماعيل والمزرعة' : 'Ismail and the Farm',
        imageUrl: 'https://example.com/story2.jpg',
      ),
    ];
  }

  Future<StoryDetailModel> getStoryDetails({
    required int id,
    required String language,
  }) async {
    final isAr = language == 'ar';
    if (id == 2) {
      return StoryDetailModel(
        id: 2,
        title: isAr ? 'إسماعيل والمزرعة' : 'Ismail and the Farm',
        imageUrl: 'https://example.com/story2.jpg',
        body: isAr
            ? 'طوّر إسماعيل مزرعته وحقق محاصيل وفيرة بفضل الدعم المستمر من المنظمة.'
            : 'Ismail developed his farm and achieved abundant harvests thanks to ongoing support.',
      );
    }
    return StoryDetailModel(
      id: 1,
      title: isAr ? 'سارة وأسرتها' : 'Sara and Her Family',
      imageUrl: 'https://example.com/story1.jpg',
      body: isAr
          ? 'لقد غيرت مساعدة المنظمة حياة سارة وأسرتها نحو الاستقرار والأمل في مستقبل أفضل.'
          : 'The organization support transformed Sara and her family life toward stability and hope.',
    );
  }
}
