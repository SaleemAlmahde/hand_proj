import '../models/annual_report_model.dart';

class ReportsMockDataSource {
  Future<List<AnnualReportModel>> getAnnualReports({
    required String language,
  }) async {
    final isAr = language == 'ar';
    return [
      AnnualReportModel(
        id: 1,
        title: isAr ? 'التقرير السنوي 2024' : 'Annual Report 2024',
        year: 2024,
        fileUrl: 'https://example.com/reports/2024.pdf',
      ),
      AnnualReportModel(
        id: 2,
        title: isAr ? 'التقرير السنوي 2023' : 'Annual Report 2023',
        year: 2023,
        fileUrl: 'https://example.com/reports/2023.pdf',
      ),
    ];
  }
}
