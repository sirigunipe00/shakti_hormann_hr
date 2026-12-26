import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class LeaveRepository {
  Future<List<RequestRecord>> list(SessionUser user);
  Future<LeaveBalance> balance(SessionUser user);
  Future<List<String>> types();
  Future<void> create({
    required SessionUser user,
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  });
}
