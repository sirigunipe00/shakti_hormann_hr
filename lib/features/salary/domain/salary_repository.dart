import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class SalaryRepository {
  Future<List<SalarySlipRecord>> list(SessionUser user);
  Future<SalarySlipRecord> detail(String id);
  Future<List<int>> download(String id);
}
