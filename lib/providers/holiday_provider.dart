import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../views/mock_data.dart';

final holidayProvider = Provider((ref) {
  return holidayMagazines;
});
