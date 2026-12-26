import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class HolidayRepository {
  Future<List<HolidayRecord>> list(SessionUser user);
}
