import '../../auth/domain/entities/session_user.dart';
import 'sales_checkin_repository.dart';

class SalesCheckinUseCases {
  SalesCheckinUseCases(this._repository);

  final SalesCheckinRepository _repository;

  Future<String> createCheckin({
    required SessionUser user,
    required String logType,
    required String time,
    required double latitude,
    required double longitude,
    String? photoPath,
  }) {
    return _repository.createCheckin(
      user: user,
      logType: logType,
      time: time,
      latitude: latitude,
      longitude: longitude,
      photoPath: photoPath,
    );
  }
}
