import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'leave_repository.dart';

class LeaveUseCases {
  LeaveUseCases(this._repository);

  final LeaveRepository _repository;

  Future<List<RequestRecord>> list(SessionUser user) => _repository.list(user);
  Future<LeaveBalance> balance(SessionUser user) => _repository.balance(user);
  Future<List<String>> types() => _repository.types();
  Future<void> create({
    required SessionUser user,
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  }) {
    return _repository.create(
      user: user,
      leaveType: leaveType,
      from: from,
      to: to,
      reason: reason,
      halfDay: halfDay,
    );
  }
}
