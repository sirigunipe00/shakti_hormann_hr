import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/checkin_repository.dart';

class CheckinRepositoryImpl implements CheckinRepository {
  CheckinRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<CheckinRecord>> list(SessionUser user) => _hr.checkins(user);
}
