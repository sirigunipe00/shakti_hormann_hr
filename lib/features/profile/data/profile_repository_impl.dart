import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<String> shiftLabel(SessionUser user) => _hr.shiftLabel(user);
}
