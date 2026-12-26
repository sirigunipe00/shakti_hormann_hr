import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<AttendanceRecord>> attendance(SessionUser user) =>
      _hr.attendance(user);

  @override
  Future<LeaveBalance> leaveBalance(SessionUser user) => _hr.leaveBalance(user);

  @override
  Future<List<HolidayRecord>> holidays(SessionUser user) => _hr.holidays(user);
}
