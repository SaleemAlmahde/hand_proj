import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// مدير الكاش المخصص لصور الشبكة (مدة بقاء 7 أيام، وبحد أقصى 150 صورة).
/// تُرك إعداد `repo` افتراضياً ليعمل بسلاسة على الموبايل والويب معاً.
class AppImageCacheManager extends CacheManager with ImageCacheManager {
  AppImageCacheManager._()
    : super(
        Config(
          key,
          stalePeriod: const Duration(days: 7),
          maxNrOfCacheObjects: 150,
        ),
      );

  static const String key = 'appImageCache';

  static final AppImageCacheManager instance = AppImageCacheManager._();
}
