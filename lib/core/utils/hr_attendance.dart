import '../../features/hr/domain/entities/hr_models.dart';
import 'hr_format.dart';

class HrAttendance {
  static int monthlyPercent({
    required DateTime now,
    required List<AttendanceRecord> attendance,
    required List<HolidayRecord> holidays,
    String dateOfJoining = '',
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);
    final joined = DateTime.tryParse(dateOfJoining);
    final joinDay = joined == null
        ? null
        : DateTime(joined.year, joined.month, joined.day);
    final byDate = {
      for (final row in attendance) row.date: row.status,
    };
    final holidayDates = {for (final row in holidays) row.date};
    final weeklyOffDays = <int>{
      for (final row in holidays)
        if (row.weeklyOff) DateTime.tryParse(row.date)?.weekday ?? -1,
    }..remove(-1);
    if (weeklyOffDays.isEmpty) {
      weeklyOffDays.add(DateTime.sunday);
    }

    var workingDays = 0;
    var attendedDays = 0.0;
    for (var day = monthStart;
        !day.isAfter(today);
        day = day.add(const Duration(days: 1))) {
      if (joinDay != null && day.isBefore(joinDay)) continue;
      final iso = HrFormat.isoDate(day);
      if (holidayDates.contains(iso) || weeklyOffDays.contains(day.weekday)) {
        continue;
      }
      final status = byDate[iso];
      final unmarkedToday = day == today && (status == null || status.isEmpty);
      if (unmarkedToday) continue;
      workingDays += 1;
      attendedDays += _credit(status);
    }
    if (workingDays == 0) return 0;
    return ((attendedDays / workingDays) * 100).round().clamp(0, 100);
  }

  static double _credit(String? status) {
    switch (status) {
      case 'Present':
      case 'Work From Home':
        return 1;
      case 'Half Day':
        return 0.5;
      default:
        return 0;
    }
  }
}
