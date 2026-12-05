import '../../domain/entities/annual_report_entity.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_mock_data_source.dart';
import '../datasources/reports_remote_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDataSource? remoteDataSource;
  final ReportsMockDataSource? mockDataSource;

  ReportsRepositoryImpl({
    this.remoteDataSource,
    this.mockDataSource,
  }) : assert(remoteDataSource != null || mockDataSource != null);

  @override
  Future<List<AnnualReportEntity>> getAnnualReports({
    required String language,
  }) async {
    if (remoteDataSource != null) {
      final models = await remoteDataSource!.getAnnualReports(
        language: language,
      );
      return models.map((m) => m.toEntity()).toList();
    }
    final models = await mockDataSource!.getAnnualReports(language: language);
    return models.map((m) => m.toEntity()).toList();
  }
}
