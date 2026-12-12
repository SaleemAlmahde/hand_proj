import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/reports_remote_data_source.dart';
import '../../data/repositories/reports_repository_impl.dart';
import '../../domain/entities/annual_report_entity.dart';
import '../../domain/repositories/reports_repository.dart';
import '../../../../core/refresh/app_refresh.dart';

final reportsRemoteDataSourceProvider = Provider<ReportsRemoteDataSource>((
  ref,
) {
  return ReportsRemoteDataSource(ref.watch(dioProvider));
});

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepositoryImpl(
    remoteDataSource: ref.watch(reportsRemoteDataSourceProvider),
  );
});

final reportsListProvider = FutureProvider<List<AnnualReportEntity>>((ref) {
  ref.watch(appRefreshProvider);

  final language = ref.watch(localeProvider).languageCode;

  return ref
      .read(appRefreshProvider.notifier)
      .track(
        ref
            .watch(reportsRepositoryProvider)
            .getAnnualReports(language: language),
      );
});
