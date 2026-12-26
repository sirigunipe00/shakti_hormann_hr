import '../../auth/domain/entities/session_user.dart';

abstract class SalesCheckinRepository {
  Future<String> createCheckin({
    required SessionUser user,
    required String logType,
    required String time,
    required double latitude,
    required double longitude,
    String? photoPath,
  });
}
