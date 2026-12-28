// import 'package:flutter_cache_manager/flutter_cache_manager.dart';
// import 'package:flutter_pdfview/flutter_pdfview.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:url_launcher/url_launcher.dart';

// import '../../../../core/widgets/header_parts.dart';

// /// صفحة عرض ملف التقرير السنوي (PDF) داخل التطبيق مع كاش محلي محفظ لمدة 14 يوماً.
// class ReportPdfViewerPage extends StatefulWidget {
//   const ReportPdfViewerPage({
//     super.key,
//     required this.title,
//     required this.fileUrl,
//   });

//   final String title;
//   final String fileUrl;

//   /// كاش مستقل للتقارير حتى لا تزاحم كاش الصور في التطبيق.
//   static final CacheManager _cacheManager = CacheManager(
//     Config(
//       'hihfad_reports_pdf_cache',
//       stalePeriod: const Duration(days: 14),
//       maxNrOfCacheObjects: 30,
//     ),
//   );

//   /// فتح القارئ فوق الشريط السفلي العائم بانتقال Fade ناعم.
//   static Future<void> show(
//     BuildContext context, {
//     required String title,
//     required String fileUrl,
//   }) {
//     final disableAnimations = MediaQuery.disableAnimationsOf(context);
//     return Navigator.of(context, rootNavigator: true).push<void>(
//       PageRouteBuilder<void>(
//         transitionDuration: disableAnimations
//             ? Duration.zero
//             : const Duration(milliseconds: 260),
//         reverseTransitionDuration: disableAnimations
//             ? Duration.zero
//             : const Duration(milliseconds: 220),
//         pageBuilder: (context, animation, secondaryAnimation) =>
//             ReportPdfViewerPage(title: title, fileUrl: fileUrl),
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           if (disableAnimations) return child;
//           return FadeTransition(
//             opacity: CurvedAnimation(
//               parent: animation,
//               curve: Curves.easeOutCubic,
//             ),
//             child: child,
//           );
//         },
//       ),
//     );
//   }

//   @override
//   State<ReportPdfViewerPage> createState() => _ReportPdfViewerPageState();
// }

// class _ReportPdfViewerPageState extends State<ReportPdfViewerPage> {
//   static const Color _darkTeal = Color(0xFF167279);
//   static const Color _turquoise = Color(0xFF00CBC4);

//   String? _localFilePath;
//   bool _isLoading = true;
//   bool _hasError = false;
//   int _totalPages = 0;
//   int _currentPage = 0;
//   int _attempt = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadPdf();
//   }

//   Future<void> _loadPdf({bool forceRefresh = false}) async {
//     setState(() {
//       _isLoading = true;
//       _hasError = false;
//       _localFilePath = null;
//       _totalPages = 0;
//       _currentPage = 0;
//       _attempt++;
//     });

//     final uri = Uri.tryParse(widget.fileUrl.trim());
//     if (uri == null || !uri.hasScheme) {
//       if (!mounted) return;
//       setState(() {
//         _isLoading = false;
//         _hasError = true;
//       });
//       return;
//     }

//     try {
//       if (forceRefresh) {
//         await ReportPdfViewerPage._cacheManager.removeFile(widget.fileUrl);
//       }
//       final file = await ReportPdfViewerPage._cacheManager.getSingleFile(
//         widget.fileUrl,
//       );
//       if (!mounted) return;
//       setState(() {
//         _localFilePath = file.path;
//         _isLoading = false;
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _isLoading = false;
//         _hasError = true;
//       });
//     }
//   }

//   Future<void> _openExternally(bool isAr) async {
//     final uri = Uri.tryParse(widget.fileUrl.trim());
//     if (uri == null) {
//       _showSnackError(isAr);
//       return;
//     }

//     final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
//     if (!launched && mounted) {
//       _showSnackError(isAr);
//     }
//   }

//   void _showSnackError(bool isAr) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(
//             isAr ? 'تعذّر فتح ملف التقرير' : 'Could not open report file',
//           ),
//         ),
//       );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isAr = Localizations.localeOf(context).languageCode == 'ar';

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFA),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // الشريط العلوي
//             Material(
//               color: Colors.white,
//               child: Container(
//                 padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
//                 decoration: const BoxDecoration(
//                   border: Border(bottom: BorderSide(color: Color(0xFFE3E8EA))),
//                 ),
//                 child: Row(
//                   children: [
//                     HeaderCircleButton(
//                       icon: Icons.arrow_back_rounded,
//                       tooltip: isAr ? 'رجوع' : 'Back',
//                       onPressed: () => Navigator.of(context).pop(),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         widget.title,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           color: _darkTeal,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     if (_totalPages > 0) ...[
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFEAF6F6),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Directionality(
//                           textDirection: TextDirection.ltr,
//                           child: Text(
//                             '${_currentPage + 1} / $_totalPages',
//                             style: const TextStyle(
//                               color: _darkTeal,
//                               fontSize: 12,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                     const SizedBox(width: 8),
//                     HeaderCircleButton(
//                       icon: Icons.open_in_new_rounded,
//                       tooltip: isAr ? 'فتح في تطبيق خارجي' : 'Open externally',
//                       onPressed: () => _openExternally(isAr),
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             // محتوى التقرير
//             Expanded(child: _buildBody(isAr)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBody(bool isAr) {
//     if (_isLoading) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const CircularProgressIndicator(color: _turquoise),
//             const SizedBox(height: 14),
//             Text(
//               isAr ? 'جارٍ تحميل التقرير...' : 'Loading report...',
//               style: const TextStyle(
//                 color: _darkTeal,
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     if (_hasError || _localFilePath == null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.picture_as_pdf_outlined,
//                 size: 48,
//                 color: Color(0xFF8AA3A5),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 isAr
//                     ? 'تعذّر عرض ملف التقرير داخل التطبيق'
//                     : 'Could not display the report PDF',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: _darkTeal,
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Wrap(
//                 spacing: 10,
//                 runSpacing: 10,
//                 alignment: WrapAlignment.center,
//                 children: [
//                   ElevatedButton(
//                     onPressed: () => _loadPdf(forceRefresh: true),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: _darkTeal,
//                       foregroundColor: Colors.white,
//                       elevation: 0,
//                       shape: const StadiumBorder(),
//                     ),
//                     child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
//                   ),
//                   OutlinedButton(
//                     onPressed: () => _openExternally(isAr),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: _darkTeal,
//                       side: const BorderSide(color: _darkTeal),
//                       shape: const StadiumBorder(),
//                     ),
//                     child: Text(isAr ? 'فتح خارجياً' : 'Open externally'),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return PDFView(
//       key: ValueKey('$_localFilePath#$_attempt'),
//       filePath: _localFilePath,
//       enableSwipe: true,
//       swipeHorizontal: false,
//       autoSpacing: true,
//       pageFling: false,
//       pageSnap: false,
//       fitPolicy: FitPolicy.WIDTH,
//       preventLinkNavigation: false,
//       onRender: (pages) {
//         if (!mounted || pages == null) return;
//         setState(() => _totalPages = pages);
//       },
//       onPageChanged: (page, total) {
//         if (!mounted) return;
//         setState(() {
//           if (page != null) _currentPage = page;
//           if (total != null) _totalPages = total;
//         });
//       },
//       onError: (_) {
//         if (!mounted) return;
//         setState(() => _hasError = true);
//       },
//       onPageError: (_, _) {},
//     );
//   }
// }
