import '../../../../core/network/api_endpoints.dart';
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
    final rawUrl = json['file_url'] as String;
    return AnnualReportModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      year: (json['year'] as num).toInt(),
      fileUrl: ApiEndpoints.resolveUrl(rawUrl) ?? rawUrl,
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
