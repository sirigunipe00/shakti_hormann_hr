import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/holiday_repository.dart';

class HolidayRepositoryImpl implements HolidayRepository {
  HolidayRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<HolidayRecord>> list(SessionUser user) => _hr.holidays(user);
}
