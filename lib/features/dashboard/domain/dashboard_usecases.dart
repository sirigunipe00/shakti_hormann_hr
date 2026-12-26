import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'dashboard_repository.dart';

class DashboardUseCases {
  DashboardUseCases(this._repository);

  final DashboardRepository _repository;

  Future<List<AttendanceRecord>> attendance(SessionUser user) =>
      _repository.attendance(user);
  Future<LeaveBalance> leaveBalance(SessionUser user) =>
      _repository.leaveBalance(user);
  Future<List<HolidayRecord>> holidays(SessionUser user) =>
      _repository.holidays(user);
}
