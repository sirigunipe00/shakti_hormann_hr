import '../../auth/domain/entities/session_user.dart';
import 'profile_repository.dart';

class ProfileUseCases {
  ProfileUseCases(this._repository);

  final ProfileRepository _repository;

  Future<String> shiftLabel(SessionUser user) => _repository.shiftLabel(user);
}
