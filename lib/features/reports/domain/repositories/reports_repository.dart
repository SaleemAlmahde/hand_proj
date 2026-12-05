import '../entities/annual_report_entity.dart';

abstract class ReportsRepository {
  Future<List<AnnualReportEntity>> getAnnualReports({
    required String language,
  });
}
