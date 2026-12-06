import 'package:hand_proj/features/home/data/datasources/home_mock_data_source.dart';
import 'package:hand_proj/features/home/domain/entities/home_entity.dart';
import 'package:hand_proj/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeMockDataSource dataSource;

  HomeRepositoryImpl({required this.dataSource});

  @override
  Future<HomeEntity> getHomeData({required String language}) async {
    final homeModel = await dataSource.getHomeData(language: language);
    return homeModel.toEntity();
  }
}

// class HomeRepositoryImpl implements HomeRepository {
//   final HomeRemoteDataSource remoteDataSource;

//   HomeRepositoryImpl({required this.remoteDataSource});

//   @override
//   Future<HomeEntity> getHomeData({required String language}) async {
//     final homeModel = await remoteDataSource.getHomeData(language: language);
//     return homeModel.toEntity();
//   }
// }
