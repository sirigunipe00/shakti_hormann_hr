import 'entities/session_user.dart';
import 'repositories/auth_repository.dart';

class AuthUseCases {
  AuthUseCases(this._repository);

  final AuthRepository _repository;

  Future<SessionUser?> restore() => _repository.restore();

  Future<SessionUser> login({
    required String username,
    required String password,
  }) {
    return _repository.login(username: username, password: password);
  }

  Future<void> logout() => _repository.logout();
}
