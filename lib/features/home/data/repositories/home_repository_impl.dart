import 'package:hand_proj/features/home/data/datasources/home_mock_data_source.dart';
import 'package:hand_proj/features/home/domain/entities/home_entity.dart';
import 'package:hand_proj/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeMockDataSource mockDataSource;

  HomeRepositoryImpl({required this.mockDataSource});

  @override
  Future<HomeEntity> getHomeData({required String language}) async {
    final homeModel = await mockDataSource.getHomeData();

    return homeModel.toEntity();
  }
}
