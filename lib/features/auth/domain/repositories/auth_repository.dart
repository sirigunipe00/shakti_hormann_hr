import '../entities/session_user.dart';

abstract class AuthRepository {
  Future<SessionUser?> restore();
  Future<SessionUser> login({
    required String username,
    required String password,
  });
  Future<void> logout();
}
