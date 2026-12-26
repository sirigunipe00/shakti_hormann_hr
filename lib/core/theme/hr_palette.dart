import 'package:flutter/material.dart';

import 'app_colors.dart';

class HrPalette {
  const HrPalette({required this.dark});

  final bool dark;

  Color get bg => dark ? const Color(0xFF0F1521) : AppColors.pageOutside;
  Color get card => dark ? const Color(0xFF1A2233) : Colors.white;
  Color get ink => dark ? const Color(0xFFEEF1F6) : const Color(0xFF1C2433);
  Color get mut => dark ? const Color(0xFFAAB4C5) : const Color(0xFF586174);
  Color get pri => dark ? const Color(0xFFA9C4F0) : AppColors.navy;
}
