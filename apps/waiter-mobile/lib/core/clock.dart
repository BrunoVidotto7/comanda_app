import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Relógio do app. Os testes o substituem para fixar o horário.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Horário atual, renovado a cada virada de minuto, para as regras que
/// dependem da hora, como as janelas de disponibilidade do cardápio.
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
