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
    final requestNo = json['request_no'];
    final status = json['status'];
    final orphansCount = json['orphans_count'];
    final createdAtRaw = json['created_at'];
    final decidedAtRaw = json['decided_at'];

    if (requestNo is! String ||
        status is! String ||
        orphansCount is! num ||
        createdAtRaw is! String) {
      throw const FormatException('Missing or invalid sponsorship fields.');
    }

    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) {
      throw const FormatException('Invalid created_at date format.');
    }

    DateTime? decidedAt;
    if (decidedAtRaw != null) {
      if (decidedAtRaw is! String) {
        throw const FormatException('Invalid decided_at field type.');
      }
      decidedAt = DateTime.tryParse(decidedAtRaw);
      if (decidedAt == null) {
        throw const FormatException('Invalid decided_at date format.');
      }
    }

    return SponsorshipRequestModel(
      requestNo: requestNo,
      status: status,
      orphansCount: orphansCount.toInt(),
      createdAt: createdAt,
      decidedAt: decidedAt,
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
