

import 'package:hand_proj/features/sponsorship/domain/entities/sponsorship_request_entity.dart';

abstract class SponsorshipRepository {
  Future<SponsorshipRequest> submitRequest({
    required String name,
    String? phone,
    String? email,
    int? orphansCount,
    String? message,
  });

  Future<SponsorshipRequest> trackRequest(String code);
}
