import 'package:flutter/material.dart';

import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

class AttendanceView {
  static const tone = {
    'Present': 'Approved',
    'Absent': 'Rejected',
    'On Leave': 'Rejected',
    'Work From Home': 'Approved',
    'Half Day': 'Pending',
  };

  static List<AttendanceRecord> matching({
    required List<AttendanceRecord> records,
    required String filter,
    required String from,
    required String to,
  }) {
    return records
        .where(
          (record) =>
              (filter == 'All' || record.status == filter) &&
              (from.isEmpty || record.date.compareTo(from) >= 0) &&
              (to.isEmpty || record.date.compareTo(to) <= 0),
        )
        .toList();
  }

  static String selectedDates(String from, String to) {
    if (from.isEmpty && to.isEmpty) return '';
    if (from.isNotEmpty && to.isNotEmpty) {
      return '${HrFormat.displayDate(from)} to ${HrFormat.displayDate(to)}';
    }
    if (from.isNotEmpty) return 'From ${HrFormat.displayDate(from)}';
    return 'Until ${HrFormat.displayDate(to)}';
  }

  static List<Widget> rows({
    required HrPalette palette,
    required List<AttendanceRecord> records,
    required String filter,
    required String from,
    required String to,
    required String employeeName,
    required ValueChanged<AttendanceRecord> onOpen,
  }) {
    final list = <Widget>[];
    for (final record in matching(
      records: records,
      filter: filter,
      from: from,
      to: to,
    )) {
      list.add(
        HrRow(
          palette: palette,
          title: HrFormat.displayDate(record.date),
          detail:
              record.employeeName.isEmpty ? employeeName : record.employeeName,
          status: record.status,
          color: HrRow.statusColors[tone[record.status] ?? ''] ?? palette.pri,
          onTap: () => onOpen(record),
        ),
      );
    }
    if (list.isEmpty) {
      return [
        HrRow(
          palette: palette,
          title: 'No records found',
          detail: 'Change the filter',
        ),
      ];
    }
    return list;
  }

  static List<Widget> detailRows({
    required HrPalette palette,
    required AttendanceRecord? record,
    required SessionUser user,
  }) {
    if (record == null) {
      return [
        HrRow(
          palette: palette,
          title: 'No attendance record',
          detail: 'Go back and choose a date',
        ),
      ];
    }
    final details = <(String, String)>[
      ('Employee', '${user.employeeId}: ${record.employeeName}'),
      ('Employee Name', record.employeeName),
      ('Status', record.status),
      if (record.leaveType.isNotEmpty) ('Leave Type', record.leaveType),
      ('Attendance Date', HrFormat.displayDate(record.date)),
      ('Company', record.company),
      ('Department', record.department),
      ('Late Entry', record.lateEntry ? 'Yes' : 'No'),
      ('Early Exit', record.earlyExit ? 'Yes' : 'No'),
    ];
    return [
      for (final item in details)
        HrRow(palette: palette, title: item.$2, detail: item.$1),
    ];
  }
}
