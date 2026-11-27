import 'dart:async';

import 'package:yakku/core/network/api_exception.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';

/// What to do with a pending local change after the server call failed.
enum SyncOutcome {
  /// The server no longer has the thing (404/410): nothing left to send.
  done,

  /// The server rejected this one change (a 4xx): leave it pending, go on.
  skip,

  /// Offline, timeout, 5xx or signed out: nothing else will work now, stop and
  /// try again on the next trigger.
  retryLater,
}

SyncOutcome classifySyncError(Object error) {
  final mapped = DioErrorMapper.map(error);
  if (mapped.kind == ApiErrorKind.notFound || mapped.statusCode == 410) {
    return SyncOutcome.done;
  }
  return switch (mapped.kind) {
    ApiErrorKind.badRequest ||
    ApiErrorKind.forbidden ||
    ApiErrorKind.conflict ||
    ApiErrorKind.validation ||
    ApiErrorKind.paymentRequired => SyncOutcome.skip,
    _ => SyncOutcome.retryLater,
  };
}

/// Runs one sync job at a time. A call while one is running asks for another
/// pass afterwards and returns the running future, so awaiting it waits for
/// everything to finish.
class SingleFlightSync {
  Future<void>? _running;
  bool _runAgain = false;

  Future<void> run(Future<void> Function() pass) {
    final running = _running;
    if (running != null) {
      _runAgain = true;
      return running;
    }
    return _running = _loop(pass).whenComplete(() => _running = null);
  }

  Future<void> _loop(Future<void> Function() pass) async {
    do {
      _runAgain = false;
      try {
        await pass();
      } catch (_) {
        // A failed pass is retried on the next trigger; callers never see it.
      }
    } while (_runAgain);
  }
}
