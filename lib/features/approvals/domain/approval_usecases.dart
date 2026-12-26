import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'approval_repository.dart';

class ApprovalUseCases {
  ApprovalUseCases(this._repository);

  final ApprovalRepository _repository;

  Future<List<RequestRecord>> pending(SessionUser user) =>
      _repository.pending(user);

  Future<void> decide({
    required SessionUser user,
    required RequestRecord request,
    required bool approve,
  }) {
    return _repository.decide(
      user: user,
      request: request,
      approve: approve,
    );
  }

  static bool canDecide(SessionUser user, RequestRecord request) {
    final approver = request.approver.trim().toLowerCase();
    if (approver.isEmpty) return false;
    return approver == user.userId.trim().toLowerCase() ||
        approver == user.email.trim().toLowerCase() ||
        approver == user.employeeId.trim().toLowerCase();
  }
}
