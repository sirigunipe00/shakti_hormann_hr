import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/approval_repository.dart';

class ApprovalRepositoryImpl implements ApprovalRepository {
  ApprovalRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<RequestRecord>> pending(SessionUser user) =>
      _hr.pendingApprovals(user);

  @override
  Future<void> decide({
    required SessionUser user,
    required RequestRecord request,
    required bool approve,
  }) {
    return _hr.decideApproval(
      user: user,
      request: request,
      approve: approve,
    );
  }
}
