import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  LeaveRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<RequestRecord>> list(SessionUser user) => _hr.leaveRequests(user);

  @override
  Future<LeaveBalance> balance(SessionUser user) => _hr.leaveBalance(user);

  @override
  Future<List<String>> types() => _hr.leaveTypes();

  @override
  Future<void> create({
    required SessionUser user,
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  }) {
    return _hr.createLeave(
      user: user,
      leaveType: leaveType,
      from: from,
      to: to,
      reason: reason,
      halfDay: halfDay,
    );
  }
}
