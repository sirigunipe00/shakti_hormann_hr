import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

abstract class ExpenseRepository {
  Future<List<RequestRecord>> list(SessionUser user);
  Future<List<String>> types();
  Future<void> create({
    required SessionUser user,
    required String expenseType,
    required String date,
    required double amount,
  });
}
