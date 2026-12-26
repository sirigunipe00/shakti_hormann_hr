import '../../auth/domain/entities/session_user.dart';

abstract class ProfileRepository {
  Future<String> shiftLabel(SessionUser user);
}
