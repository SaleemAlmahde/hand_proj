import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/core/network/dio_client.dart';
import 'package:hand_proj/features/sponsorship/domain/entities/sponsorship_request_entity.dart';

import '../../data/datasources/sponsorship_remote_data_source.dart';
import '../../data/repositories/sponsorship_repository_impl.dart';
import '../../domain/repositories/sponsorship_repository.dart';

final sponsorshipRemoteDataSourceProvider =
    Provider<SponsorshipRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return SponsorshipRemoteDataSource(dio);
});

final sponsorshipRepositoryProvider = Provider<SponsorshipRepository>((ref) {
  final remoteDataSource = ref.watch(sponsorshipRemoteDataSourceProvider);
  return SponsorshipRepositoryImpl(remoteDataSource);
});

class SubmitSponsorshipNotifier
    extends Notifier<AsyncValue<SponsorshipRequest?>> {
  @override
  AsyncValue<SponsorshipRequest?> build() => const AsyncData(null);

  Future<SponsorshipRequest?> submit({
    required String name,
    String? phone,
    String? email,
    int? orphansCount,
    String? message,
  }) async {
    if (state.isLoading) return null;

    state = const AsyncLoading();
    try {
      final repository = ref.read(sponsorshipRepositoryProvider);
      final result = await repository.submitRequest(
        name: name,
        phone: phone,
        email: email,
        orphansCount: orphansCount,
        message: message,
      );
      state = AsyncData(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  void reset() => state = const AsyncData(null);
}

final submitSponsorshipProvider = NotifierProvider<
    SubmitSponsorshipNotifier, AsyncValue<SponsorshipRequest?>>(
  SubmitSponsorshipNotifier.new,
);

class TrackSponsorshipNotifier
    extends Notifier<AsyncValue<SponsorshipRequest?>> {
  @override
  AsyncValue<SponsorshipRequest?> build() => const AsyncData(null);

  Future<SponsorshipRequest?> track(String code) async {
    if (state.isLoading) return null;

    state = const AsyncLoading();
    try {
      final repository = ref.read(sponsorshipRepositoryProvider);
      final result = await repository.trackRequest(code);
      state = AsyncData(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  void reset() => state = const AsyncData(null);
}

final trackSponsorshipProvider = NotifierProvider<
    TrackSponsorshipNotifier, AsyncValue<SponsorshipRequest?>>(
  TrackSponsorshipNotifier.new,
);
