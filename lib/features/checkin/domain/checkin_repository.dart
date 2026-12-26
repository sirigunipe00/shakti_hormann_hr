import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class CheckinRepository {
  Future<List<CheckinRecord>> list(SessionUser user);
}
