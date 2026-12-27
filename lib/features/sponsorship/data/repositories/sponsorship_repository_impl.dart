import 'package:hand_proj/features/sponsorship/domain/entities/sponsorship_request_entity.dart';

import '../../domain/repositories/sponsorship_repository.dart';
import '../datasources/sponsorship_remote_data_source.dart';

class SponsorshipRepositoryImpl implements SponsorshipRepository {
  const SponsorshipRepositoryImpl(this._remoteDataSource);

  final SponsorshipRemoteDataSource _remoteDataSource;

  @override
  Future<SponsorshipRequest> submitRequest({
    required String name,
    String? phone,
    String? email,
    int? orphansCount,
    String? message,
  }) async {
    final model = await _remoteDataSource.submitRequest(
      name: name,
      phone: phone,
      email: email,
      orphansCount: orphansCount,
      message: message,
    );
    return model.toEntity();
  }

  @override
  Future<SponsorshipRequest> trackRequest(String code) async {
    final model = await _remoteDataSource.trackRequest(code);
    return model.toEntity();
  }
}
