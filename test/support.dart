import 'dart:math';

import 'package:epopeja_karta/state/app_state.dart';

/// Deterministic [Random] that replays a scripted sequence of `nextInt`
/// results in order. Callers pick values already accounting for any `+1`
/// the call site applies; [max] itself is ignored.
class SeqRandom implements Random {
  /// Creates a fake random source that replays [sequence] in order.
  SeqRandom(this.sequence);

  /// Scripted results, consumed one per `nextInt` call.
  final List<int> sequence;

  int _i = 0;

  @override
  int nextInt(int max) => sequence[_i++];

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

/// Returns a [Clock] that starts at [start] and advances by one minute on
/// every call, so every commit made in a test gets a distinct timestamp.
Clock tickingClock(DateTime start) {
  var current = start;
  return () {
    final now = current;
    current = current.add(const Duration(minutes: 1));
    return now;
  };
}
