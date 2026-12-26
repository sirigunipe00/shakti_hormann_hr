import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/utils/hr_attendance.dart';
import '../../../core/utils/hr_format.dart';
import '../../approvals/domain/approval_usecases.dart';
import '../../attendance/domain/attendance_usecases.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../checkin/domain/checkin_usecases.dart';
import '../../dashboard/domain/dashboard_usecases.dart';
import '../../expenses/domain/expense_usecases.dart';
import '../../holidays/domain/holiday_usecases.dart';
import '../../leave/domain/leave_usecases.dart';
import '../../notifications/domain/notification_usecases.dart';
import '../../profile/domain/profile_usecases.dart';
import '../../salary/domain/salary_usecases.dart';
import '../../sales_checkin/domain/sales_checkin_usecases.dart';
import '../domain/entities/hr_models.dart';

class HrState extends Equatable {
  const HrState({
    this.loading = false,
    this.error = '',
    this.message = '',
    this.shiftLabel = '',
    this.checkIn = '--:--',
    this.checkOut = '--:--',
    this.leaveBalance = 0,
    this.pendingCount = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.halfDayCount = 0,
    this.attendancePercent = 0,
    this.requests = const [],
    this.approvals = const [],
    this.attendance = const [],
    this.checkins = const [],
    this.holidays = const [],
    this.notifications = const [],
    this.leaveTypes = const [],
    this.expenseTypes = const [],
    this.salarySlips = const [],
    this.selectedSlip,
    this.selectedAttendance,
    this.selectedRequest,
    this.nextHoliday,
  });

  final bool loading;
  final String error;
  final String message;
  final String shiftLabel;
  final String checkIn;
  final String checkOut;
  final double leaveBalance;
  final int pendingCount;
  final int presentCount;
  final int absentCount;
  final int halfDayCount;
  final int attendancePercent;
  final List<RequestRecord> requests;
  final List<RequestRecord> approvals;
  final List<AttendanceRecord> attendance;
  final List<CheckinRecord> checkins;
  final List<HolidayRecord> holidays;
  final List<NotificationRecord> notifications;
  final List<String> leaveTypes;
  final List<String> expenseTypes;
  final List<SalarySlipRecord> salarySlips;
  final SalarySlipRecord? selectedSlip;
  final AttendanceRecord? selectedAttendance;
  final RequestRecord? selectedRequest;
  final HolidayRecord? nextHoliday;

  HrState copyWith({
    bool? loading,
    String? error,
    String? message,
    String? shiftLabel,
    String? checkIn,
    String? checkOut,
    double? leaveBalance,
    int? pendingCount,
    int? presentCount,
    int? absentCount,
    int? halfDayCount,
    int? attendancePercent,
    List<RequestRecord>? requests,
    List<RequestRecord>? approvals,
    List<AttendanceRecord>? attendance,
    List<CheckinRecord>? checkins,
    List<HolidayRecord>? holidays,
    List<NotificationRecord>? notifications,
    List<String>? leaveTypes,
    List<String>? expenseTypes,
    List<SalarySlipRecord>? salarySlips,
    SalarySlipRecord? selectedSlip,
    AttendanceRecord? selectedAttendance,
    RequestRecord? selectedRequest,
    HolidayRecord? nextHoliday,
  }) {
    return HrState(
      loading: loading ?? this.loading,
      error: error ?? this.error,
      message: message ?? this.message,
      shiftLabel: shiftLabel ?? this.shiftLabel,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      leaveBalance: leaveBalance ?? this.leaveBalance,
      pendingCount: pendingCount ?? this.pendingCount,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      halfDayCount: halfDayCount ?? this.halfDayCount,
      attendancePercent: attendancePercent ?? this.attendancePercent,
      requests: requests ?? this.requests,
      approvals: approvals ?? this.approvals,
      attendance: attendance ?? this.attendance,
      checkins: checkins ?? this.checkins,
      holidays: holidays ?? this.holidays,
      notifications: notifications ?? this.notifications,
      leaveTypes: leaveTypes ?? this.leaveTypes,
      expenseTypes: expenseTypes ?? this.expenseTypes,
      salarySlips: salarySlips ?? this.salarySlips,
      selectedSlip: selectedSlip ?? this.selectedSlip,
      selectedAttendance: selectedAttendance ?? this.selectedAttendance,
      selectedRequest: selectedRequest ?? this.selectedRequest,
      nextHoliday: nextHoliday ?? this.nextHoliday,
    );
  }

  @override
  List<Object?> get props => [
        loading,
        error,
        message,
        shiftLabel,
        checkIn,
        checkOut,
        leaveBalance,
        pendingCount,
        presentCount,
        absentCount,
        halfDayCount,
        attendancePercent,
        requests,
        approvals,
        attendance,
        checkins,
        holidays,
        notifications,
        leaveTypes,
        expenseTypes,
        salarySlips,
        selectedSlip,
        selectedAttendance,
        selectedRequest,
        nextHoliday,
      ];
}

class HrCubit extends Cubit<HrState> {
  HrCubit({
    required this.user,
    required LeaveUseCases leaveUseCases,
    required AttendanceUseCases attendanceUseCases,
    required ExpenseUseCases expenseUseCases,
    required SalaryUseCases salaryUseCases,
    required CheckinUseCases checkinUseCases,
    required HolidayUseCases holidayUseCases,
    required NotificationUseCases notificationUseCases,
    required ApprovalUseCases approvalUseCases,
    required DashboardUseCases dashboardUseCases,
    required ProfileUseCases profileUseCases,
    required SalesCheckinUseCases salesCheckinUseCases,
  })  : _leave = leaveUseCases,
        _attendance = attendanceUseCases,
        _expenses = expenseUseCases,
        _salary = salaryUseCases,
        _checkin = checkinUseCases,
        _holidays = holidayUseCases,
        _notifications = notificationUseCases,
        _approvals = approvalUseCases,
        _dashboard = dashboardUseCases,
        _profile = profileUseCases,
        _sales = salesCheckinUseCases,
        super(const HrState());

  final SessionUser user;
  final LeaveUseCases _leave;
  final AttendanceUseCases _attendance;
  final ExpenseUseCases _expenses;
  final SalaryUseCases _salary;
  final CheckinUseCases _checkin;
  final HolidayUseCases _holidays;
  final NotificationUseCases _notifications;
  final ApprovalUseCases _approvals;
  final DashboardUseCases _dashboard;
  final ProfileUseCases _profile;
  final SalesCheckinUseCases _sales;

  Future<void> loadHome() => _run(() async {
        final today = HrFormat.isoDate(DateTime.now());
        final checkins = await _checkin.list(user);
        final todayLogs =
            checkins.where((item) => item.time.startsWith(today)).toList();
        final ins = todayLogs.where((item) => item.logType == 'IN').toList();
        final outs = todayLogs.where((item) => item.logType == 'OUT').toList();
        final approvals = await _approvals.pending(user);
        emit(state.copyWith(
          checkins: checkins,
          approvals: approvals,
          pendingCount: approvals.length,
          checkIn: ins.isEmpty ? '--:--' : HrFormat.timeLabel(ins.last.time),
          checkOut:
              outs.isEmpty ? '--:--' : HrFormat.timeLabel(outs.first.time),
        ));
      });

  Future<void> loadDashboard() => _run(() async {
        final now = DateTime.now();
        final monthStart = HrFormat.isoDate(DateTime(now.year, now.month, 1));
        final monthEnd = HrFormat.isoDate(DateTime(now.year, now.month + 1, 0));
        final attendance = await _dashboard.attendance(user);
        final month = attendance
            .where((row) =>
                row.date.compareTo(monthStart) >= 0 &&
                row.date.compareTo(monthEnd) <= 0)
            .toList();
        final present = month.where((row) => row.status == 'Present').length;
        final absent = month.where((row) => row.status == 'Absent').length;
        final half = month.where((row) => row.status == 'Half Day').length;
        final balance = await _dashboard.leaveBalance(user);
        final holidays = await _dashboard.holidays(user);
        final today = HrFormat.isoDate(DateTime.now());
        HolidayRecord? next;
        for (final holiday in holidays) {
          if (!holiday.weeklyOff && holiday.date.compareTo(today) >= 0) {
            if (next == null || holiday.date.compareTo(next.date) < 0) {
              next = holiday;
            }
          }
        }
        emit(state.copyWith(
          attendance: attendance,
          holidays: holidays,
          nextHoliday: next,
          leaveBalance: balance.remaining,
          presentCount: present,
          absentCount: absent,
          halfDayCount: half,
          attendancePercent: HrAttendance.monthlyPercent(
            now: now,
            attendance: month,
            holidays: holidays,
            dateOfJoining: user.dateOfJoining,
          ),
        ));
      });

  Future<void> loadProfile() => _run(() async {
        emit(state.copyWith(shiftLabel: await _profile.shiftLabel(user)));
      });

  Future<void> loadLeave() => _run(() async {
        final balance = await _leave.balance(user);
        emit(state.copyWith(
          requests: await _leave.list(user),
          leaveTypes: await _leave.types(),
          leaveBalance: balance.remaining,
        ));
      });

  Future<void> loadAttendanceRequests() => _run(() async {
        emit(state.copyWith(requests: await _attendance.requests(user)));
      });

  Future<void> loadExpenses() => _run(() async {
        emit(state.copyWith(
          requests: await _expenses.list(user),
          expenseTypes: await _expenses.types(),
        ));
      });

  Future<void> loadAllRequests() => _run(() async {
        final leaves = await _leave.list(user);
        final attendance = await _attendance.requests(user);
        final expenses = await _expenses.list(user);
        emit(state.copyWith(requests: [...leaves, ...attendance, ...expenses]));
      });

  Future<void> loadAttendance() => _run(() async {
        emit(state.copyWith(attendance: await _attendance.list(user)));
      });

  Future<void> loadAttendanceDetail(String id) => _run(() async {
        emit(state.copyWith(
          selectedAttendance: await _attendance.detail(id),
        ));
      });

  Future<void> loadCheckins() => _run(() async {
        emit(state.copyWith(checkins: await _checkin.list(user)));
      });

  Future<void> loadHolidays() => _run(() async {
        emit(state.copyWith(holidays: await _holidays.list(user)));
      });

  Future<void> loadNotifications() => _run(() async {
        emit(state.copyWith(notifications: await _notifications.list(user)));
      });

  Future<void> loadApprovals() => _run(() async {
        final approvals = await _approvals.pending(user);
        emit(state.copyWith(
          approvals: approvals,
          pendingCount: approvals.length,
        ));
      });

  Future<void> decideApproval({
    required RequestRecord request,
    required bool approve,
  }) =>
      _run(() async {
        await _approvals.decide(
          user: user,
          request: request,
          approve: approve,
        );
        final approvals = await _approvals.pending(user);
        emit(state.copyWith(
          approvals: approvals,
          pendingCount: approvals.length,
          message: approve ? 'Request approved' : 'Request rejected',
        ));
      });

  Future<void> loadSalary() => _run(() async {
        emit(state.copyWith(salarySlips: await _salary.list(user)));
      });

  Future<void> loadSalaryDetail(String id) => _run(() async {
        emit(state.copyWith(selectedSlip: await _salary.detail(id)));
      });

  Future<void> createLeave({
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  }) =>
      _run(() async {
        await _leave.create(
          user: user,
          leaveType: leaveType,
          from: from,
          to: to,
          reason: reason,
          halfDay: halfDay,
        );
        emit(state.copyWith(
          message: 'Request created',
          requests: await _leave.list(user),
        ));
      });

  Future<void> createAttendanceRequest({
    required String reason,
    required String from,
    required String to,
    required String explanation,
  }) =>
      _run(() async {
        await _attendance.createRequest(
          user: user,
          reason: reason,
          from: from,
          to: to,
          explanation: explanation,
        );
        emit(state.copyWith(
          message: 'Request created',
          requests: await _attendance.requests(user),
        ));
      });

  Future<void> createExpense({
    required String expenseType,
    required String date,
    required double amount,
  }) =>
      _run(() async {
        await _expenses.create(
          user: user,
          expenseType: expenseType,
          date: date,
          amount: amount,
        );
        emit(state.copyWith(
          message: 'Request created',
          requests: await _expenses.list(user),
        ));
      });

  Future<void> downloadSalary(String id) => _run(() async {
        final bytes = await _salary.download(id);
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/Salary_slip_$id.pdf');
        await file.writeAsBytes(bytes, flush: true);
        emit(state.copyWith(message: 'Salary slip saved'));
      });

  void selectRequest(RequestRecord request) {
    emit(state.copyWith(selectedRequest: request));
  }

  void selectAttendance(AttendanceRecord record) {
    emit(state.copyWith(selectedAttendance: record));
  }

  Future<void> submitSalesCheckin({
    required String logType,
    required String time,
    required double latitude,
    required double longitude,
    String? photoPath,
  }) =>
      _run(() async {
        await _sales.createCheckin(
          user: user,
          logType: logType,
          time: time,
          latitude: latitude,
          longitude: longitude,
          photoPath: photoPath,
        );
        emit(state.copyWith(
          checkins: await _checkin.list(user),
          message: logType == 'OUT' ? 'Check-out saved' : 'Check-in saved',
        ));
      });

  void clearMessage() {
    emit(state.copyWith(message: '', error: ''));
  }

  void clearError() {
    if (state.error.isEmpty) return;
    emit(state.copyWith(error: ''));
  }

  Future<void> _run(Future<void> Function() action) async {
    emit(state.copyWith(loading: true, error: '', message: ''));
    try {
      await action();
      emit(state.copyWith(loading: false));
    } on AppException catch (error) {
      emit(state.copyWith(loading: false, error: error.message));
    } catch (_) {
      emit(state.copyWith(
        loading: false,
        error: 'Unable to load data from ERPNext.',
      ));
    }
  }
}
