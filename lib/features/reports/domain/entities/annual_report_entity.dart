class AnnualReportEntity {
  final int id;
  final String? title;
  final int year;
  final String fileUrl;

  const AnnualReportEntity({
    required this.id,
    this.title,
    required this.year,
    required this.fileUrl,
  });
}
