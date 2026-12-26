import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class NotificationRepository {
  Future<List<NotificationRecord>> list(SessionUser user);
}
