import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final appRefreshProvider = NotifierProvider<AppRefreshController, int>(
  AppRefreshController.new,
);

class AppRefreshController extends Notifier<int> {
  Set<Future<void>>? _refreshRequests;

  Future<void>? _refreshing;

  @override
  int build() => 0;

  /// Tracks requests started during the current global refresh.
  Future<T> track<T>(Future<T> request) {
    final requests = _refreshRequests;

    if (requests == null) {
      return request;
    }

    final completion = request.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    requests.add(completion);

    completion.then((_) {
      requests.remove(completion);
    });

    return request;
  }

  /// Starts one global refresh. Concurrent calls share the same operation.
  Future<void> refresh() {
    final currentRefresh = _refreshing;

    if (currentRefresh != null) {
      return currentRefresh;
    }

    final completer = Completer<void>();

    final trackedRequests = <Future<void>>{};

    _refreshRequests = trackedRequests;
    _refreshing = completer.future;

    _performRefresh(trackedRequests).then(
      (_) => completer.complete(),
      onError: (Object error, StackTrace stackTrace) {
        completer.completeError(error, stackTrace);
      },
    );

    return completer.future;
  }

  Future<void> _performRefresh(Set<Future<void>> requests) async {
    try {
      state++;

      await ref.container.pump();

      while (requests.isNotEmpty) {
        await Future.wait(List<Future<void>>.of(requests));
      }
    } finally {
      if (identical(_refreshRequests, requests)) {
        _refreshRequests = null;
        _refreshing = null;
      }
    }
  }
}
