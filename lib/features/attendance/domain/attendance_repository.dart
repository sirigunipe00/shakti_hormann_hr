import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceRecord>> list(SessionUser user);
  Future<AttendanceRecord> detail(String id);
  Future<List<RequestRecord>> requests(SessionUser user);
  Future<void> createRequest({
    required SessionUser user,
    required String reason,
    required String from,
    required String to,
    required String explanation,
  });
}
