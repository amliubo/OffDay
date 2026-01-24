import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offday/providers/holiday_page_provider.dart';
import 'package:offday/providers/holiday_provider.dart';

class CountdownState {
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
  final bool ongoing;
  final bool isPast;

  CountdownState({
    this.days = 0,
    this.hours = 0,
    this.minutes = 0,
    this.seconds = 0,
    this.ongoing = false,
    this.isPast = false,
  });
}

class CountdownNotifier extends StateNotifier<CountdownState> {
  final Ref ref;
  Timer? _timer;

  CountdownNotifier(this.ref) : super(CountdownState()) {
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    final holidays = ref.read(holidayProvider);
    final currentIndex = ref.read(holidayPageProvider).currentIndex;

    if (holidays.isEmpty) return;

    final holiday = holidays[currentIndex];
    final now = DateTime.now();
    final end = DateTime(
      holiday.endDate.year,
      holiday.endDate.month,
      holiday.endDate.day,
      23,
      59,
      59,
    );

    if (now.isAfter(end)) {
      state = CountdownState(isPast: true);
      return;
    }

    Duration diff;
    bool ongoing = false;

    if (now.isBefore(holiday.startDate)) {
      diff = holiday.startDate.difference(now);
    } else {
      ongoing = true;
      diff = end.difference(now);
    }

    state = CountdownState(
      days: diff.inDays,
      hours: diff.inHours % 24,
      minutes: diff.inMinutes % 60,
      seconds: diff.inSeconds % 60,
      ongoing: ongoing,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final countdownProvider =
    StateNotifierProvider<CountdownNotifier, CountdownState>((ref) {
      return CountdownNotifier(ref);
    });
