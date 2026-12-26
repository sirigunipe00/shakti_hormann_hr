import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<AttendanceRecord>> list(SessionUser user) => _hr.attendance(user);

  @override
  Future<AttendanceRecord> detail(String id) => _hr.attendanceDetail(id);

  @override
  Future<List<RequestRecord>> requests(SessionUser user) =>
      _hr.attendanceRequests(user); 

  @override
  Future<void> createRequest({
    required SessionUser user,
    required String reason,
    required String from,
    required String to,
    required String explanation,
  }) {
    return _hr.createAttendanceRequest(
      user: user,
      reason: reason,
      from: from,
      to: to,
      explanation: explanation,
    );
  }
}
