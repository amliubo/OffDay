import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offday/providers/holiday_provider.dart';
import '../views/mock_data.dart';

class HolidayPageState {
  final int currentIndex;
  final PageController pageController;

  HolidayPageState({required this.currentIndex, required this.pageController});
}

class HolidayPageNotifier extends StateNotifier<HolidayPageState> {
  HolidayPageNotifier(List<HolidayMagazine> holidays) : super(_initialState(holidays));

  static HolidayPageState _initialState(List<HolidayMagazine> holidays) {
    final initialIndex = _findNearestHolidayIndex(holidays);
    return HolidayPageState(
      currentIndex: initialIndex,
      pageController: PageController(initialPage: initialIndex),
    );
  }

  void onPageChanged(int index) {
    state = HolidayPageState(currentIndex: index, pageController: state.pageController);
  }

  static int _findNearestHolidayIndex(List<HolidayMagazine> holidays) {
    final now = DateTime.now();
    for (int i = 0; i < holidays.length; i++) {
      if (now.isBefore(_holidayEnd(holidays[i]))) {
        return i;
      }
    }
    return 0;
  }

  static DateTime _holidayEnd(HolidayMagazine h) => DateTime(
        h.endDate.year,
        h.endDate.month,
        h.endDate.day,
        23,
        59,
        59,
      );

  @override
  void dispose() {
    state.pageController.dispose();
    super.dispose();
  }
}

final holidayPageProvider = StateNotifierProvider<HolidayPageNotifier, HolidayPageState>((ref) {
  final holidays = ref.watch(holidayProvider);
  return HolidayPageNotifier(holidays);
});
