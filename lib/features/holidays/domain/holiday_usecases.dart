import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'holiday_repository.dart';

class HolidayUseCases {
  HolidayUseCases(this._repository);

  final HolidayRepository _repository;

  Future<List<HolidayRecord>> list(SessionUser user) => _repository.list(user);
}
