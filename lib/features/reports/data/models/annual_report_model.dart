import '../../domain/entities/annual_report_entity.dart';

class AnnualReportModel {
  final int id;
  final String? title;
  final int year;
  final String fileUrl;

  const AnnualReportModel({
    required this.id,
    this.title,
    required this.year,
    required this.fileUrl,
  });

  factory AnnualReportModel.fromJson(Map<String, dynamic> json) {
    return AnnualReportModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      year: (json['year'] as num).toInt(),
      fileUrl: json['file_url'] as String,
    );
  }

  AnnualReportEntity toEntity() {
    return AnnualReportEntity(
      id: id,
      title: title,
      year: year,
      fileUrl: fileUrl,
    );
  }
}
