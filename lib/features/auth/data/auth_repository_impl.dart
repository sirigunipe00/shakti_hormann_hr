import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/frappe_client.dart';
import '../../../core/storage/session_storage.dart';
import '../domain/entities/session_user.dart';
import '../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FrappeClient client,
    required SessionStorage storage,
  })  : _client = client,
        _storage = storage;

  final FrappeClient _client;
  final SessionStorage _storage;

  @override
  Future<SessionUser?> restore() async {
    final credentials = await _storage.read();
    if (credentials == null) return null;
    try {
      _applyCredentials(credentials);
      return await _loadEmployee();
    } catch (_) {
      await logout();
      return null;
    }
  }

  @override
  Future<SessionUser> login({
    required String username,
    required String password,
  }) async {
    final user = username.trim();
    final pwd = password.trim();
    if (user.isEmpty || pwd.isEmpty) {
      throw const AppException('Enter the username and password.');
    }

    final result = await _client.login(user, pwd);
    if (result.hasKeys) {
      _client.setToken(result.apiKey!, result.apiSecret!);
    } else if (result.sid != null && result.sid!.isNotEmpty) {
      _client.setSessionCookie(result.sid!);
    } else {
      throw const AppException(
        'Login succeeded but no session keys were returned.',
      );
    }
    if (kDebugMode) {
      if (result.hasKeys) {
        debugPrint('AUTH TOKEN token ${result.apiKey}:${result.apiSecret}');
      } else {
        debugPrint('AUTH TOKEN Cookie sid=${result.sid}');
      }
    }

    final session = await _loadEmployee();
    await _storage.save(
      SessionCredentials(
        apiKey: result.apiKey,
        apiSecret: result.apiSecret,
        sid: result.sid,
        username: user,
      ),
    );
    await _storage.saveUserJson(session.toJson());
    return session;
  }

  @override
  Future<void> logout() async {
    await _client.logoutRemote();
    _client.clearToken();
    await _storage.clear();
  }

  void _applyCredentials(SessionCredentials credentials) {
    if (credentials.hasKeys) {
      _client.setToken(credentials.apiKey!, credentials.apiSecret!);
      return;
    }
    if (credentials.sid != null && credentials.sid!.isNotEmpty) {
      _client.setSessionCookie(credentials.sid!);
      return;
    }
    throw const AppException('No saved session was found.');
  }

  Future<SessionUser> _loadEmployee() async {
    final userId = await _client.getLoggedUser();
    final employees = await _client.getList(
      'Employee',
      fields: const [
        'name',
        'employee_name',
        'first_name',
        'designation',
        'department',
        'company',
        'date_of_joining',
        'holiday_list',
        'default_shift',
        'leave_approver',
        'expense_approver',
        'user_id',
        'status',
      ],
      filters: [
        ['user_id', '=', userId],
      ],
      limit: 1,
    );
    if (employees.isEmpty) {
      _client.clearToken();
      throw const AppException(
        'This user is not linked to an Employee record.',
      );
    }
    final employee = employees.first;
    final account = await _loadUserAccount(userId);
    return SessionUser(
      userId: userId,
      userName: account.$1,
      email: account.$2,
      employeeId: '${employee['name'] ?? ''}',
      employeeName: '${employee['employee_name'] ?? ''}',
      firstName: '${employee['first_name'] ?? employee['employee_name'] ?? ''}',
      designation: '${employee['designation'] ?? ''}',
      department: '${employee['department'] ?? ''}',
      company: '${employee['company'] ?? ''}',
      dateOfJoining: '${employee['date_of_joining'] ?? ''}',
      holidayList: '${employee['holiday_list'] ?? ''}',
      defaultShift: '${employee['default_shift'] ?? ''}',
      leaveApprover: '${employee['leave_approver'] ?? ''}',
      expenseApprover: '${employee['expense_approver'] ?? ''}',
    );
  }

  Future<(String, String)> _loadUserAccount(String userId) async {
    try {
      final user = await _client.getDoc('User', userId);
      final userName = _firstNonEmpty([
        user['username'],
        user['full_name'],
        user['first_name'],
      ]);
      final email = _firstNonEmpty([user['email'], userId]);
      return (userName, email);
    } catch (_) {
      return ('', userId);
    }
  }

  String _firstNonEmpty(List<dynamic> values) {
    for (final value in values) {
      final text = '${value ?? ''}'.trim();
      if (text.isNotEmpty && text != 'null') return text;
    }
    return '';
  }
}
