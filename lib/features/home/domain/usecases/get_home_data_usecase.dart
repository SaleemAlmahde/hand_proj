import 'package:hand_proj/features/home/domain/entities/home_entity.dart';
import 'package:hand_proj/features/home/domain/repositories/home_repository.dart';

class GetHomeDataUseCase {
  final HomeRepository repository;

  GetHomeDataUseCase(this.repository);

  Future<HomeEntity> call({required String language}) {
    return repository.getHomeData(language: language);
  }
}
