import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class DashboardRepository {
  Future<List<AttendanceRecord>> attendance(SessionUser user);
  Future<LeaveBalance> leaveBalance(SessionUser user);
  Future<List<HolidayRecord>> holidays(SessionUser user);
}
