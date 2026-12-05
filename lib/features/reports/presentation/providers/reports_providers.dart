import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../data/datasources/reports_mock_data_source.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/entities/annual_report_entity.dart';
import '../../domain/repositories/reports_repository.dart';

final reportsMockDataSourceProvider = Provider<ReportsMockDataSource>((ref) {
  return ReportsMockDataSource();
});

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepositoryImpl(
    mockDataSource: ref.watch(reportsMockDataSourceProvider),
  );
});

final reportsListProvider = FutureProvider<List<AnnualReportEntity>>((ref) {
  final language = ref.watch(localeProvider).languageCode;
  return ref
      .watch(reportsRepositoryProvider)
      .getAnnualReports(language: language);
});
