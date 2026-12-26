import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class ApprovalRepository {
  Future<List<RequestRecord>> pending(SessionUser user);
  Future<void> decide({
    required SessionUser user,
    required RequestRecord request,
    required bool approve,
  });
}
