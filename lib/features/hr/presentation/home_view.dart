import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../icons.dart';

class HomeView {
  static const tiles = [
    ('Leave requests', 'leave'),
    ('Attendance requests', 'att'),
    ('Expenses', 'exp'),
    ('Attendance summary', 'sum'),
    ('Attendance', 'atd'),
    ('Check-in list', 'log'),
    ('Check-in', 'sales'),
    ('Holiday calendar', 'hol'),
    ('Salary slips', 'pay'),
  ];

  static String tileLabel(String label, String screen, String designation) {
    if (screen != 'sales') return label;
    return designation.trim().toLowerCase() == 'sales representative'
        ? 'Sales Check-in'
        : 'Check-in';
  }

  static Widget pendingBanner({
    required int pendingCount,
    required VoidCallback onReview,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$pendingCount Pending approvals',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onReview,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Text(
                'Review now',
                style: TextStyle(
                  color: AppColors.ctaInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget tile({
    required HrPalette palette,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 100),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(12),
          border:
              const Border(top: BorderSide(color: AppColors.orange, width: 3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StrokeIcon(
              AppIcons.tiles[index],
              color: AppColors.orange,
              size: 26,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.pri,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
