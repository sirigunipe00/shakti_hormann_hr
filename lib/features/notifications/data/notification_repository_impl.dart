import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<NotificationRecord>> list(SessionUser user) =>
      _hr.notifications(user);
}
