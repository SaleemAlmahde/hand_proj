import 'package:hand_proj/features/sponsorship/domain/entities/sponsorship_request_entity.dart';

class SponsorshipRequestModel {
  const SponsorshipRequestModel({
    required this.requestNo,
    required this.status,
    required this.orphansCount,
    required this.createdAt,
    required this.decidedAt,
  });

  final String requestNo;
  final String status;
  final int orphansCount;
  final DateTime createdAt;
  final DateTime? decidedAt;

  factory SponsorshipRequestModel.fromJson(Map<String, dynamic> json) {
    return SponsorshipRequestModel(
      requestNo: json['request_no'] as String,
      status: json['status'] as String,
      orphansCount: (json['orphans_count'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      decidedAt: json['decided_at'] != null
          ? DateTime.parse(json['decided_at'] as String)
          : null,
    );
  }

  SponsorshipRequest toEntity() {
    return SponsorshipRequest(
      requestNo: requestNo,
      status: SponsorshipRequestStatus.fromValue(status),
      orphansCount: orphansCount,
      createdAt: createdAt,
      decidedAt: decidedAt,
    );
  }
}
