import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app clock. Tests replace it to pin the time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Current time, refreshed at every minute change, for the rules that depend on
/// the time, such as the menu availability windows.
final currentMinuteProvider =
    NotifierProvider.autoDispose<MinuteClock, DateTime>(MinuteClock.new);

class MinuteClock extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    ref.onDispose(() => _timer?.cancel());
    final now = clock();
    _scheduleNextTick(clock, now);
    return now;
  }

  void _scheduleNextTick(DateTime Function() clock, DateTime now) {
    _timer?.cancel();
    final untilNextMinute =
        const Duration(minutes: 1) -
        Duration(seconds: now.second, milliseconds: now.millisecond);
    _timer = Timer(untilNextMinute, () {
      final next = clock();
      state = next;
      _scheduleNextTick(clock, next);
    });
  }
}
