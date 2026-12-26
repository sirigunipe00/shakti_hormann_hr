import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/salary_repository.dart';

class SalaryRepositoryImpl implements SalaryRepository {
  SalaryRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<SalarySlipRecord>> list(SessionUser user) =>
      _hr.salarySlips(user);

  @override
  Future<SalarySlipRecord> detail(String id) => _hr.salarySlipDetail(id);

  @override
  Future<List<int>> download(String id) => _hr.downloadSalarySlip(id);
}
