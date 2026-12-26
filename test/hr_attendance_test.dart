import 'package:flutter_test/flutter_test.dart';
import 'package:shakti_hormann_hr/core/utils/hr_attendance.dart';
import 'package:shakti_hormann_hr/features/hr/domain/entities/hr_models.dart';

AttendanceRecord _row(String date, String status) {
  return AttendanceRecord(
    id: date,
    employeeName: 'Test',
    date: date,
    status: status,
    company: 'Shakti Hormann',
    department: '',
    lateEntry: false,
    earlyExit: false,
    leaveType: '',
  );
}

HolidayRecord _holiday(String date, {bool weeklyOff = false}) {
  return HolidayRecord(
    date: date,
    description: weeklyOff ? 'Sunday' : 'Holiday',
    weeklyOff: weeklyOff,
  );
}

void main() {
  test('counts half day as half attendance against marked working days', () {
    final holidays = [
      for (final date in [
        '2026-12-05',
        '2026-12-06',
        '2026-12-12',
        '2026-12-13',
        '2026-12-19',
        '2026-12-20',
      ])
        _holiday(date, weeklyOff: true),
    ];
    final attendance = <AttendanceRecord>[
      for (var day = 1; day <= 21; day++)
        if (![5, 6, 9, 12, 13, 16, 19, 20].contains(day))
          _row('2026-12-${day.toString().padLeft(2, '0')}', 'Present'),
      _row('2026-12-09', 'Absent'),
      _row('2026-12-16', 'Half Day'),
    ];

    expect(
      HrAttendance.monthlyPercent(
        now: DateTime(2026, 12, 22),
        attendance: attendance,
        holidays: holidays,
      ),
      90,
    );
  });

  test('uses elapsed working days when most dates are unmarked', () {
    expect(
      HrAttendance.monthlyPercent(
        now: DateTime(2026, 12, 23),
        attendance: [_row('2026-12-22', 'Present')],
        holidays: [
          _holiday('2026-12-06', weeklyOff: true),
          _holiday('2026-12-13', weeklyOff: true),
        ],
      ),
      5,
    );
  });

  test('includes today after attendance is marked', () {
    expect(
      HrAttendance.monthlyPercent(
        now: DateTime(2026, 12, 23),
        attendance: [
          _row('2026-12-22', 'Present'),
          _row('2026-12-23', 'Present'),
        ],
        holidays: [
          _holiday('2026-12-06', weeklyOff: true),
          _holiday('2026-12-13', weeklyOff: true),
        ],
      ),
      10,
    );
  });
}
