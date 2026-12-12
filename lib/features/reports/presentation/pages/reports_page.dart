import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/refresh/app_refresh_indicator.dart';
import '../../domain/entities/annual_report_entity.dart';
import '../providers/reports_providers.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);

  Future<void> _openReport(
    BuildContext context,
    String fileUrl,
    bool isAr,
  ) async {
    final uri = Uri.tryParse(fileUrl);
    if (uri == null) {
      _showError(context, isAr);
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);

    if (!launched) {
      final external = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!external && context.mounted) {
        _showError(context, isAr);
      }
    }
  }

  void _showError(BuildContext context, bool isAr) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr ? 'تعذّر فتح ملف التقرير' : 'Could not open report file',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final reportsAsync = ref.watch(reportsListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFA),
      body: SafeArea(
        child: Column(
          children: [
            _ReportsHeader(
              isAr: isAr,
              onToggleLanguage: () {
                ref.read(localeProvider.notifier).toggleLocale();
              },
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                isAr ? 'التقارير السنوية' : 'Annual Reports',
                style: const TextStyle(
                  color: _darkTeal,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: reportsAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const Center(
                  child: CircularProgressIndicator(color: _turquoise),
                ),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isAr
                              ? 'تعذّر تحميل التقارير السنوية'
                              : 'Failed to load annual reports',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(reportsListProvider),
                          child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                ),

                data: (reports) {
                  return AppRefreshIndicator(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: reports.isEmpty ? 1 : reports.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        if (reports.isEmpty) {
                          return SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.6,
                            child: Center(
                              child: Text(
                                isAr
                                    ? 'لا توجد تقارير سنوية حالياً'
                                    : 'No annual reports yet',
                              ),
                            ),
                          );
                        }

                        final report = reports[index];
                        return _ReportCard(
                          report: report,
                          isAr: isAr,
                          onOpen: () =>
                              _openReport(context, report.fileUrl, isAr),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsHeader extends StatelessWidget {
  final bool isAr;
  final VoidCallback onToggleLanguage;

  const _ReportsHeader({required this.isAr, required this.onToggleLanguage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: ReportsPage._darkTeal,
          ),
          const Text(
            'HiHFAD',
            style: TextStyle(
              color: ReportsPage._turquoise,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: onToggleLanguage,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                isAr ? 'EN | ع' : 'ع | EN',
                style: const TextStyle(
                  color: ReportsPage._darkTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.person_outline,
            color: ReportsPage._darkTeal,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final AnnualReportEntity report;
  final bool isAr;
  final VoidCallback onOpen;

  const _ReportCard({
    required this.report,
    required this.isAr,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final title =
        report.title ??
        (isAr
            ? 'التقرير السنوي ${report.year}'
            : 'Annual Report ${report.year}');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3E8EA)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: ReportsPage._darkTeal,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ReportsPage._darkTeal,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: onOpen,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ReportsPage._darkTeal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        isAr ? 'فتح' : 'Open',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
