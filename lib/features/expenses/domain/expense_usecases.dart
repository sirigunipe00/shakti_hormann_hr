import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import 'expense_repository.dart';

class ExpenseUseCases {
  ExpenseUseCases(this._repository);

  final ExpenseRepository _repository;

  Future<List<RequestRecord>> list(SessionUser user) => _repository.list(user);
  Future<List<String>> types() => _repository.types();
  Future<void> create({
    required SessionUser user,
    required String expenseType,
    required String date,
    required double amount,
  }) {
    return _repository.create(
      user: user,
      expenseType: expenseType,
      date: date,
      amount: amount,
    );
  }
}
