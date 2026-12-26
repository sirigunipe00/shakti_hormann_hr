import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../icons.dart';
import '../theme/app_colors.dart';
import '../theme/hr_palette.dart';

class HrHero extends StatelessWidget {
  const HrHero({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class HrDonut extends StatelessWidget {
  const HrDonut({
    super.key,
    required this.palette,
    required this.percent,
  });

  final HrPalette palette;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: CustomPaint(
                painter: HrDonutPainter(percent: percent),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      Text('Attendance', style: TextStyle(color: palette.ink)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HrDonutPainter extends CustomPainter {
  HrDonutPainter({required this.percent});

  final int percent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 70.0;
    final track = Paint()
      ..color = const Color(0xFF8892A6).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    final progress = Paint()
      ..color = AppColors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    final sweep = (percent.clamp(0, 100) / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(covariant HrDonutPainter oldDelegate) =>
      oldDelegate.percent != percent;
}

class HrStatsGrid extends StatelessWidget {
  const HrStatsGrid({
    super.key,
    required this.palette,
    required this.stats,
    required this.cols,
  });

  final HrPalette palette;
  final List<(String, String, Color)> stats;
  final int cols;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += cols) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      final cells = <Widget>[];
      for (var c = 0; c < cols; c++) {
        if (c > 0) cells.add(const SizedBox(width: 8));
        final index = i + c;
        if (index >= stats.length) {
          cells.add(const Expanded(child: SizedBox()));
          continue;
        }
        final s = stats[index];
        cells.add(
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    s.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: s.$3,
                    ),
                  ),
                  Text(
                    s.$1,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: palette.ink),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      rows.add(
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells));
    }
    return Column(children: rows);
  }
}

class HrRow extends StatelessWidget {
  const HrRow({
    super.key,
    required this.palette,
    required this.title,
    required this.detail,
    this.status = '',
    this.color,
    this.onTap,
  });

  final HrPalette palette;
  final String title;
  final String detail;
  final String status;
  final Color? color;
  final VoidCallback? onTap;

  static const statusColors = {
    'Approved': Color(0xFF1C3D6F),
    'Pending': Color(0xFF8A5716),
    'Rejected': Color(0xFFB3261E),
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: palette.ink,
                    ),
                  ),
                  Text(
                    detail,
                    style: TextStyle(fontSize: 12, color: palette.mut),
                  ),
                ],
              ),
            ),
            if (status.isNotEmpty) ...[
              const SizedBox(width: 10),
              Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color ?? statusColors[status] ?? AppColors.navy,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HrMessage extends StatelessWidget {
  const HrMessage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
  }
}

class HrChip extends StatelessWidget {
  const HrChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.navy),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: selected ? Colors.white : AppColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}

class HrLabeled extends StatelessWidget {
  const HrLabeled({
    super.key,
    required this.palette,
    required this.label,
    required this.child,
  });

  final HrPalette palette;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: palette.ink)),
        child,
      ],
    );
  }
}

class HrInputBox extends StatelessWidget {
  const HrInputBox({
    super.key,
    required this.palette,
    required this.child,
    this.onTap,
  });

  final HrPalette palette;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: palette.card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      ),
    );
  }
}

class HrBottomNav extends StatelessWidget {
  const HrBottomNav({
    super.key,
    required this.palette,
    required this.current,
    required this.onSelect,
  });

  final HrPalette palette;
  final String current;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('home', 'Home', AppIcons.home),
      ('dash', 'Dashboard', AppIcons.dash),
      ('profile', 'Profile', AppIcons.profile),
    ];
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        border: const Border(top: BorderSide(color: Color(0xFFE1E4EA))),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(item.$1),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: palette.card,
                    border: Border(
                      top: BorderSide(
                        color: current == item.$1
                            ? AppColors.orange
                            : Colors.white,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StrokeIcon(item.$3, color: palette.pri),
                      const SizedBox(height: 3),
                      Text(
                        item.$2,
                        style: TextStyle(
                          color: palette.pri,
                          fontSize: 12,
                          fontWeight: current == item.$1
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

List<Widget> withGap(List<Widget> children) {
  final out = <Widget>[];
  for (var i = 0; i < children.length; i++) {
    if (i > 0) out.add(const SizedBox(height: 10));
    out.add(children[i]);
  }
  return out;
}
