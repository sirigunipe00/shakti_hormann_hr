import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'attendance_repository.dart';

class AttendanceUseCases {
  AttendanceUseCases(this._repository);

  final AttendanceRepository _repository;

  static const reasons = ['On Duty', 'Work From Home'];

  Future<List<AttendanceRecord>> list(SessionUser user) =>
      _repository.list(user);
  Future<AttendanceRecord> detail(String id) => _repository.detail(id);
  Future<List<RequestRecord>> requests(SessionUser user) =>
      _repository.requests(user);
  Future<void> createRequest({
    required SessionUser user,
    required String reason,
    required String from,
    required String to,
    required String explanation,
  }) {
    return _repository.createRequest(
      user: user,
      reason: reason,
      from: from,
      to: to,
      explanation: explanation,
    );
  }
}
