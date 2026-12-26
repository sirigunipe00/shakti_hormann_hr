import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../../hr/domain/repositories/hr_repository.dart';
import '../domain/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._hr);

  final HrRepository _hr;

  @override
  Future<List<RequestRecord>> list(SessionUser user) => _hr.expenseClaims(user);

  @override
  Future<List<String>> types() => _hr.expenseTypes();

  @override
  Future<void> create({
    required SessionUser user,
    required String expenseType,
    required String date,
    required double amount,
  }) {
    return _hr.createExpense(
      user: user,
      expenseType: expenseType,
      date: date,
      amount: amount,
    );
  }
}
