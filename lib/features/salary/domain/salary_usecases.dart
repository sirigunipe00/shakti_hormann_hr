import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'salary_repository.dart';

class SalaryUseCases {
  SalaryUseCases(this._repository);

  final SalaryRepository _repository;

  Future<List<SalarySlipRecord>> list(SessionUser user) =>
      _repository.list(user);
  Future<SalarySlipRecord> detail(String id) => _repository.detail(id);
  Future<List<int>> download(String id) => _repository.download(id);
}
