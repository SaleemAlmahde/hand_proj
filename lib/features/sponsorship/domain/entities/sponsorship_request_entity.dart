class SponsorshipRequest {
  final String requestNo;
  final SponsorshipRequestStatus status;
  final int orphansCount;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const SponsorshipRequest({
    required this.requestNo,
    required this.status,
    required this.orphansCount,
    required this.createdAt,
    required this.decidedAt,
  });
}

enum SponsorshipRequestStatus {
  underReview('under_review'),
  approved('approved'),
  rejected('rejected'),
  unknown('unknown');

  const SponsorshipRequestStatus(this.value);
  final String value;

  static SponsorshipRequestStatus fromValue(String value) {
    return SponsorshipRequestStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => SponsorshipRequestStatus.unknown,
    );
  }
}
