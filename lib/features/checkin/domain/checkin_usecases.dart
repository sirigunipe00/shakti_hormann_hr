import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'checkin_repository.dart';

class CheckinUseCases {
  CheckinUseCases(this._repository);

  final CheckinRepository _repository;

  Future<List<CheckinRecord>> list(SessionUser user) => _repository.list(user);
}
