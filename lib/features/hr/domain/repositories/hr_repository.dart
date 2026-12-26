import '../../../auth/domain/entities/session_user.dart';
import '../entities/hr_models.dart';

abstract class HrRepository {
  Future<String> shiftLabel(SessionUser user);
  Future<List<CheckinRecord>> checkins(SessionUser user,
      {String? from, String? to});
  Future<List<AttendanceRecord>> attendance(
    SessionUser user, {
    String? status,
    String? from,
    String? to,
  });
  Future<AttendanceRecord> attendanceDetail(String id);
  Future<List<HolidayRecord>> holidays(SessionUser user);
  Future<LeaveBalance> leaveBalance(SessionUser user);
  Future<List<String>> leaveTypes();
  Future<List<String>> expenseTypes();
  Future<List<RequestRecord>> leaveRequests(SessionUser user);
  Future<List<RequestRecord>> attendanceRequests(SessionUser user);
  Future<List<RequestRecord>> expenseClaims(SessionUser user);
  Future<List<RequestRecord>> pendingApprovals(SessionUser user);
  Future<void> decideApproval({
    required SessionUser user,
    required RequestRecord request,
    required bool approve,
  });
  Future<void> createLeave({
    required SessionUser user,
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  });
  Future<void> createAttendanceRequest({
    required SessionUser user,
    required String reason,
    required String from,
    required String to,
    required String explanation,
  });
  Future<void> createExpense({
    required SessionUser user,
    required String expenseType,
    required String date,
    required double amount,
  });
  Future<List<SalarySlipRecord>> salarySlips(SessionUser user);
  Future<SalarySlipRecord> salarySlipDetail(String id);
  Future<List<int>> downloadSalarySlip(String id);
  Future<List<NotificationRecord>> notifications(SessionUser user);
}
