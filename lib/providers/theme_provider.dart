import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offday/providers/holiday_page_provider.dart';
import 'package:offday/providers/holiday_provider.dart';

final themeProvider = Provider<ThemeData>((ref) {
  final holidays = ref.watch(holidayProvider);
  final currentIndex = ref.watch(holidayPageProvider).currentIndex;
  final seedColor = holidays.isEmpty ? Colors.blue : holidays[currentIndex].themeColor;

  return ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    fontFamily: 'SF Pro Display',
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    ),
  );
});

final darkThemeProvider = Provider<ThemeData>((ref) {
  final holidays = ref.watch(holidayProvider);
  final currentIndex = ref.watch(holidayPageProvider).currentIndex;
  final seedColor = holidays.isEmpty ? Colors.blue : holidays[currentIndex].themeColor;

  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: 'SF Pro Display',
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    ),
  );
});
