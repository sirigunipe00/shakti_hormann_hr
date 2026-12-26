import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'notification_repository.dart';

class NotificationUseCases {
  NotificationUseCases(this._repository);

  final NotificationRepository _repository;

  Future<List<NotificationRecord>> list(SessionUser user) =>
      _repository.list(user);
}
