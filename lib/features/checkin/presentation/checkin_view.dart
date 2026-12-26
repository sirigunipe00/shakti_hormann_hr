import 'package:flutter/material.dart';

import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../hr/domain/entities/hr_models.dart';

class CheckinView {
  static List<String> visibleDates({
    required List<CheckinRecord> records,
    required String from,
    required String to,
  }) {
    final dates = <String>{};
    for (final record in records) {
      final date = record.time.length >= 10 ? record.time.substring(0, 10) : '';
      if (date.isEmpty) continue;
      if (from.isNotEmpty && date.compareTo(from) < 0) continue;
      if (to.isNotEmpty && date.compareTo(to) > 0) continue;
      dates.add(date);
    }
    return dates.toList()..sort((a, b) => b.compareTo(a));
  }

  static int visibleCount({
    required List<CheckinRecord> records,
    required String from,
    required String to,
  }) {
    return visibleDates(records: records, from: from, to: to).length;
  }

  static List<Widget> rows({
    required HrPalette palette,
    required List<CheckinRecord> records,
    required String from,
    required String to,
    List<String>? dates,
  }) {
    final grouped = <String, List<CheckinRecord>>{};
    for (final record in records) {
      final date = record.time.length >= 10 ? record.time.substring(0, 10) : '';
      if (date.isEmpty) continue;
      if (from.isNotEmpty && date.compareTo(from) < 0) continue;
      if (to.isNotEmpty && date.compareTo(to) > 0) continue;
      grouped.putIfAbsent(date, () => []).add(record);
    }
    final visible = dates ?? visibleDates(records: records, from: from, to: to);
    if (visible.isEmpty) {
      return [
        HrRow(
          palette: palette,
          title: 'No check-ins found',
          detail: 'Change the dates',
        ),
      ];
    }
    return [
      for (final date in visible)
        HrRow(
          palette: palette,
          title: HrFormat.shortDate(date),
          detail: _detail(grouped[date]!),
          status: _status(grouped[date]!),
        ),
    ];
  }

  static String _detail(List<CheckinRecord> logs) {
    final ordered = [...logs]..sort((a, b) => a.time.compareTo(b.time));
    final firstIn = ordered.where((item) => item.logType == 'IN');
    final lastOut = ordered.where((item) => item.logType == 'OUT');
    if (firstIn.isEmpty && lastOut.isEmpty) {
      return ordered.map((item) => HrFormat.timeLabel(item.time)).join(', ');
    }
    if (lastOut.isEmpty) {
      return 'In ${HrFormat.timeLabel(firstIn.first.time)}';
    }
    if (firstIn.isEmpty) {
      return 'Out ${HrFormat.timeLabel(lastOut.last.time)}';
    }
    return '${HrFormat.timeLabel(firstIn.first.time)} to ${HrFormat.timeLabel(lastOut.last.time)}';
  }

  static String _status(List<CheckinRecord> logs) {
    final hasOut = logs.any((item) => item.logType == 'OUT');
    return hasOut ? 'Logged' : 'Today';
  }
}
