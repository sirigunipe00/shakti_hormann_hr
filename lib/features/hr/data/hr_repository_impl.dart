import '../../../core/error/app_exception.dart';
import '../../../core/network/frappe_client.dart';
import '../../../core/utils/hr_format.dart';
import '../../auth/domain/entities/session_user.dart';
import '../domain/entities/hr_models.dart';
import '../domain/repositories/hr_repository.dart';

class HrRepositoryImpl implements HrRepository {
  HrRepositoryImpl(this._client);

  final FrappeClient _client;

  @override
  Future<String> shiftLabel(SessionUser user) async {
    if (user.defaultShift.isEmpty) return 'Shift not assigned';
    final shift = await _client.getDoc('Shift Type', user.defaultShift);
    final start = HrFormat.timeLabel('1970-01-01 ${shift['start_time'] ?? ''}');
    final end = HrFormat.timeLabel('1970-01-01 ${shift['end_time'] ?? ''}');
    return '${user.defaultShift}, $start to $end';
  }

  @override
  Future<List<CheckinRecord>> checkins(
    SessionUser user, {
    String? from,
    String? to,
  }) async {
    final filters = <List<dynamic>>[
      ['employee', '=', user.employeeId],
    ];
    if (from != null && from.isNotEmpty) {
      filters.add(['time', '>=', '$from 00:00:00']);
    }
    if (to != null && to.isNotEmpty) {
      filters.add(['time', '<=', '$to 23:59:59']);
    }
    final rows = await _client.getAll(
      'Employee Checkin',
      fields: const ['name', 'time', 'log_type', 'latitude', 'longitude'],
      filters: filters,
      orderBy: 'time desc',
    );
    return rows
        .map(
          (row) => CheckinRecord(
            id: '${row['name'] ?? ''}',
            time: '${row['time'] ?? ''}',
            logType: '${row['log_type'] ?? ''}',
            latitude: _num(row['latitude']),
            longitude: _num(row['longitude']),
          ),
        )
        .toList();
  }

  @override
  Future<List<AttendanceRecord>> attendance(
    SessionUser user, {
    String? status,
    String? from,
    String? to,
  }) async {
    final filters = <List<dynamic>>[
      ['employee', '=', user.employeeId],
      ['docstatus', '=', 1],
    ];
    if (status != null && status.isNotEmpty && status != 'All') {
      filters.add(['status', '=', status]);
    }
    if (from != null && from.isNotEmpty) {
      filters.add(['attendance_date', '>=', from]);
    }
    if (to != null && to.isNotEmpty) {
      filters.add(['attendance_date', '<=', to]);
    }
    final rows = await _client.getAll(
      'Attendance',
      fields: const [
        'name',
        'employee_name',
        'attendance_date',
        'status',
        'company',
        'department',
        'late_entry',
        'early_exit',
        'leave_type',
      ],
      filters: filters,
      orderBy: 'attendance_date desc',
    );
    return rows.map(_attendanceFrom).toList();
  }

  @override
  Future<AttendanceRecord> attendanceDetail(String id) async {
    return _attendanceFrom(await _client.getDoc('Attendance', id));
  }

  @override
  Future<List<HolidayRecord>> holidays(SessionUser user) async {
    final listName = await _holidayListName(user);
    if (listName.isEmpty) return [];
    final doc = await _client.getDoc('Holiday List', listName);
    final rows = doc['holidays'];
    if (rows is! List) return [];
    return rows.whereType<Map>().map((row) {
      return HolidayRecord(
        date: '${row['holiday_date'] ?? ''}',
        description: '${row['description'] ?? ''}',
        weeklyOff: row['weekly_off'] == 1 || row['weekly_off'] == true,
      );
    }).toList();
  }

  @override
  Future<LeaveBalance> leaveBalance(SessionUser user) async {
    final message = await _client.callMethod(
      'hrms.hr.doctype.leave_application.leave_application.get_leave_details',
      query: {
        'employee': user.employeeId,
        'date': HrFormat.isoDate(DateTime.now()),
      },
    );
    if (message is! Map) {
      return const LeaveBalance(remaining: 0, pending: 0);
    }
    final allocation = message['leave_allocation'];
    var remaining = 0.0;
    var pending = 0.0;
    if (allocation is Map) {
      for (final value in allocation.values) {
        if (value is Map) {
          remaining += _num(value['remaining_leaves']);
          pending += _num(value['leaves_pending_approval']);
        }
      }
    }
    return LeaveBalance(remaining: remaining, pending: pending);
  }

  @override
  Future<List<String>> leaveTypes() async {
    final rows = await _client.getList('Leave Type', fields: const ['name']);
    final types = rows
        .map((row) => '${row['name']}')
        .where((name) => name == 'Leave Without Pay')
        .toList();
    return types.isEmpty ? const ['Leave Without Pay'] : types;
  }

  @override
  Future<List<String>> expenseTypes() async {
    final rows =
        await _client.getList('Expense Claim Type', fields: const ['name']);
    return rows.map((row) => '${row['name']}').toList();
  }

  @override
  Future<List<RequestRecord>> leaveRequests(SessionUser user) async {
    final rows = await _client.getAll(
      'Leave Application',
      fields: const [
        'name',
        'leave_type',
        'description',
        'status',
        'from_date',
        'to_date',
        'leave_approver',
        'docstatus',
        'half_day',
      ],
      filters: [
        ['employee', '=', user.employeeId],
      ],
      orderBy: 'from_date desc',
    );
    return rows.map(_leaveFrom).toList();
  }

  @override
  Future<List<RequestRecord>> attendanceRequests(SessionUser user) async {
    final rows = await _client.getAll(
      'Attendance Request',
      fields: const [
        'name',
        'reason',
        'explanation',
        'from_date',
        'to_date',
        'docstatus',
      ],
      filters: [
        ['employee', '=', user.employeeId],
      ],
      orderBy: 'from_date desc',
    );
    return rows.map(_attendanceRequestFrom).toList();
  }

  @override
  Future<List<RequestRecord>> expenseClaims(SessionUser user) async {
    final rows = await _client.getAll(
      'Expense Claim',
      fields: const [
        'name',
        'approval_status',
        'total_claimed_amount',
        'posting_date',
        'expense_approver',
        'docstatus',
        'remark',
      ],
      filters: [
        ['employee', '=', user.employeeId],
      ],
      orderBy: 'posting_date desc',
    );
    return rows.map(_expenseFrom).toList();
  }

  @override
  Future<List<RequestRecord>> pendingApprovals(SessionUser user) async {
    final approverIds = {
      if (user.userId.isNotEmpty) user.userId,
      if (user.email.isNotEmpty) user.email,
      if (user.employeeId.isNotEmpty) user.employeeId,
    }.toList();
    final leaves = await _pendingLeaves(user, approverIds);
    final attendance = await _pendingAttendance(user, approverIds);
    final expenses = await _pendingExpenses(user, approverIds);
    return [...leaves, ...attendance, ...expenses];
  }

  Future<List<RequestRecord>> _pendingLeaves(
    SessionUser user,
    List<String> approverIds,
  ) async {
    const fields = [
      'name',
      'leave_type',
      'description',
      'status',
      'from_date',
      'to_date',
      'leave_approver',
      'docstatus',
      'employee',
      'employee_name',
    ];
    final own = await _client.getList(
      'Leave Application',
      fields: fields,
      filters: [
        ['status', '=', 'Open'],
        ['employee', '=', user.employeeId],
      ],
    );
    final assigned = await _tryList(
      'Leave Application',
      fields: fields,
      filters: [
        ['status', '=', 'Open'],
        ['leave_approver', 'in', approverIds],
      ],
      enabled: approverIds.isNotEmpty,
    );
    return _uniqueRequests([...own, ...assigned].map(_leaveFrom));
  }

  Future<List<RequestRecord>> _pendingAttendance(
    SessionUser user,
    List<String> approverIds,
  ) async {
    const fields = [
      'name',
      'reason',
      'explanation',
      'from_date',
      'to_date',
      'docstatus',
      'employee',
      'employee_name',
    ];
    final own = await _client.getList(
      'Attendance Request',
      fields: fields,
      filters: [
        ['docstatus', '=', 0],
        ['employee', '=', user.employeeId],
      ],
    );
    final assignedEmployees = await _employeesForApprover(approverIds);
    final assigned = await _tryList(
      'Attendance Request',
      fields: fields,
      filters: [
        ['docstatus', '=', 0],
        ['employee', 'in', assignedEmployees],
      ],
      enabled: assignedEmployees.isNotEmpty,
    );
    final rows = [...own, ...assigned];
    final approvers = await _leaveApproversFor(
      rows
          .map((row) => '${row['employee'] ?? ''}')
          .where((id) => id != user.employeeId)
          .toSet(),
    );
    return _uniqueRequests(
      rows.map((row) {
        final employeeId = '${row['employee'] ?? ''}';
        final approver = employeeId == user.employeeId
            ? user.leaveApprover
            : (approvers[employeeId] ?? '');
        return _attendanceRequestFrom(row, approver: approver);
      }),
    );
  }

  Future<List<RequestRecord>> _pendingExpenses(
    SessionUser user,
    List<String> approverIds,
  ) async {
    const fields = [
      'name',
      'approval_status',
      'total_claimed_amount',
      'posting_date',
      'expense_approver',
      'docstatus',
      'employee',
      'employee_name',
      'remark',
    ];
    final own = await _client.getList(
      'Expense Claim',
      fields: fields,
      filters: [
        ['approval_status', '=', 'Draft'],
        ['employee', '=', user.employeeId],
      ],
    );
    final assigned = await _tryList(
      'Expense Claim',
      fields: fields,
      filters: [
        ['approval_status', '=', 'Draft'],
        ['expense_approver', 'in', approverIds],
      ],
      enabled: approverIds.isNotEmpty,
    );
    return _uniqueRequests([...own, ...assigned].map(_expenseFrom));
  }

  Future<List<String>> _employeesForApprover(List<String> approverIds) async {
    final rows = await _tryList(
      'Employee',
      fields: const ['name'],
      filters: [
        ['leave_approver', 'in', approverIds],
      ],
      enabled: approverIds.isNotEmpty,
    );
    return rows
        .map((row) => '${row['name'] ?? ''}')
        .where((id) => id.isNotEmpty)
        .toList();
  }

  Future<Map<String, String>> _leaveApproversFor(Set<String> employeeIds) async {
    final ids = employeeIds.where((id) => id.isNotEmpty).toList();
    final rows = await _tryList(
      'Employee',
      fields: const ['name', 'leave_approver'],
      filters: [
        ['name', 'in', ids],
      ],
      enabled: ids.isNotEmpty,
    );
    return {
      for (final row in rows)
        '${row['name'] ?? ''}': '${row['leave_approver'] ?? ''}',
    };
  }

  Future<List<Map<String, dynamic>>> _tryList(
    String doctype, {
    required List<String> fields,
    required List<List<dynamic>> filters,
    required bool enabled,
  }) async {
    if (!enabled) return [];
    try {
      return await _client.getList(
        doctype,
        fields: fields,
        filters: filters,
      );
    } on AppException {
      return [];
    }
  }

  List<RequestRecord> _uniqueRequests(Iterable<RequestRecord> records) {
    final seen = <String>{};
    final unique = <RequestRecord>[];
    for (final record in records) {
      final key = '${record.category}:${record.id}';
      if (seen.add(key)) unique.add(record);
    }
    return unique;
  }

  @override
  Future<void> decideApproval({
    required SessionUser user,
    required RequestRecord request,
    required bool approve,
  }) async {
    final approver = request.approver.trim().toLowerCase();
    final matches = approver.isNotEmpty &&
        (approver == user.userId.trim().toLowerCase() ||
            approver == user.email.trim().toLowerCase() ||
            approver == user.employeeId.trim().toLowerCase());
    if (!matches) {
      throw const AppException('You are not the approver for this request.');
    }
    switch (request.category) {
      case 'Leave':
        await _client.updateDoc('Leave Application', request.id, {
          'status': approve ? 'Approved' : 'Rejected',
        });
        await _client.submitDoc(
          await _client.getDoc('Leave Application', request.id),
        );
        break;
      case 'Attendance':
        if (approve) {
          await _client.submitDoc(
            await _client.getDoc('Attendance Request', request.id),
          );
        } else {
          await _client.deleteDoc('Attendance Request', request.id);
        }
        break;
      case 'Expense':
        await _client.updateDoc('Expense Claim', request.id, {
          'approval_status': approve ? 'Approved' : 'Rejected',
        });
        await _client.submitDoc(
          await _client.getDoc('Expense Claim', request.id),
        );
        break;
      default:
        throw const AppException('This request cannot be reviewed.');
    }
  }

  @override
  Future<void> createLeave({
    required SessionUser user,
    required String leaveType,
    required String from,
    required String to,
    required String reason,
    required bool halfDay,
  }) async {
    if (user.leaveApprover.isEmpty) {
      throw const AppException('No leave approver is set for this employee.');
    }
    await _client.createDoc('Leave Application', {
      'employee': user.employeeId,
      'leave_type': leaveType,
      'from_date': from,
      'to_date': to,
      'description': reason,
      'half_day': halfDay ? 1 : 0,
      'leave_approver': user.leaveApprover,
      'company': user.company,
      'posting_date': HrFormat.isoDate(DateTime.now()),
      'status': 'Open',
    });
  }

  @override
  Future<void> createAttendanceRequest({
    required SessionUser user,
    required String reason,
    required String from,
    required String to,
    required String explanation,
  }) async {
    await _client.createDoc('Attendance Request', {
      'employee': user.employeeId,
      'from_date': from,
      'to_date': to,
      'reason': reason,
      'explanation': explanation,
      'company': user.company,
    });
  }

  @override
  Future<void> createExpense({
    required SessionUser user,
    required String expenseType,
    required String date,
    required double amount,
  }) async {
    if (user.expenseApprover.isEmpty) {
      throw const AppException('No expense approver is set for this employee.');
    }
    await _client.createDoc('Expense Claim', {
      'employee': user.employeeId,
      'company': user.company,
      'posting_date': date,
      'expense_approver': user.expenseApprover,
      'expenses': [
        {
          'expense_type': expenseType,
          'amount': amount,
          'expense_date': date,
          'description': 'Expense claim',
        }
      ],
    });
  }

  @override
  Future<List<SalarySlipRecord>> salarySlips(SessionUser user) async {
    final rows = await _client.getList(
      'Salary Slip',
      fields: const [
        'name',
        'start_date',
        'end_date',
        'net_pay',
        'docstatus',
        'employee',
        'employee_name',
      ],
      filters: [
        ['employee', '=', user.employeeId],
        ['docstatus', '=', 1],
      ],
      orderBy: 'start_date desc',
    );
    return rows
        .map(
          (row) => SalarySlipRecord(
            id: '${row['name'] ?? ''}',
            startDate: '${row['start_date'] ?? ''}',
            endDate: '${row['end_date'] ?? ''}',
            netPay: _num(row['net_pay']),
            earnings: const [],
            deductions: const [],
            employeeId: '${row['employee'] ?? ''}',
            employeeName: '${row['employee_name'] ?? ''}',
          ),
        )
        .toList();
  }

  @override
  Future<SalarySlipRecord> salarySlipDetail(String id) async {
    final doc = await _client.getDoc('Salary Slip', id);
    return SalarySlipRecord(
      id: '${doc['name'] ?? id}',
      startDate: '${doc['start_date'] ?? ''}',
      endDate: '${doc['end_date'] ?? ''}',
      netPay: _num(doc['net_pay']),
      earnings: _lines(doc['earnings']),
      deductions: _lines(doc['deductions']),
      employeeId: '${doc['employee'] ?? ''}',
      employeeName: '${doc['employee_name'] ?? ''}',
      designation: '${doc['designation'] ?? ''}',
      company: '${doc['company'] ?? ''}',
      salaryStructure: '${doc['salary_structure'] ?? ''}',
      payrollFrequency: '${doc['payroll_frequency'] ?? ''}',
      postingDate: '${doc['posting_date'] ?? ''}',
      status: '${doc['status'] ?? ''}',
      totalWorkingDays: _num(doc['total_working_days']),
      paymentDays: _num(doc['payment_days']),
      absentDays: _num(doc['absent_days']),
      grossPay: _num(doc['gross_pay']),
      totalDeduction: _num(doc['total_deduction']),
      totalInWords: '${doc['total_in_words'] ?? ''}',
    );
  }

  @override
  Future<List<int>> downloadSalarySlip(String id) {
    return _client.downloadPdf(doctype: 'Salary Slip', name: id);
  }

  @override
  Future<List<NotificationRecord>> notifications(SessionUser user) async {
    final rows = await _client.getList(
      'Notification Log',
      fields: const ['name', 'subject', 'email_content', 'document_type'],
      filters: [
        ['for_user', '=', user.userId],
      ],
      orderBy: 'creation desc',
    );
    return rows
        .map(
          (row) => NotificationRecord(
            id: '${row['name'] ?? ''}',
            subject: _strip('${row['subject'] ?? 'Notification'}'),
            detail: '${row['document_type'] ?? ''}',
          ),
        )
        .toList();
  }

  Future<String> _holidayListName(SessionUser user) async {
    final assigned = user.holidayList.trim();
    if (assigned.isNotEmpty && assigned != 'null') return assigned;
    if (user.company.trim().isEmpty) return '';
    try {
      final company = await _client.getDoc('Company', user.company);
      final fallback = '${company['default_holiday_list'] ?? ''}'.trim();
      if (fallback.isEmpty || fallback == 'null') return '';
      return fallback;
    } catch (_) {
      return '';
    }
  }

  AttendanceRecord _attendanceFrom(Map<String, dynamic> row) {
    return AttendanceRecord(
      id: '${row['name'] ?? ''}',
      employeeName: '${row['employee_name'] ?? ''}',
      date: '${row['attendance_date'] ?? ''}',
      status: '${row['status'] ?? ''}',
      company: '${row['company'] ?? ''}',
      department: '${row['department'] ?? ''}',
      lateEntry: row['late_entry'] == 1 || row['late_entry'] == true,
      earlyExit: row['early_exit'] == 1 || row['early_exit'] == true,
      leaveType: '${row['leave_type'] ?? ''}',
    );
  }

  RequestRecord _leaveFrom(Map<String, dynamic> row) {
    final status = '${row['status'] ?? ''}';
    return RequestRecord(
      id: '${row['name'] ?? ''}',
      category: 'Leave',
      title: '${row['leave_type'] ?? 'Leave'}',
      detail: '${row['description'] ?? row['employee_name'] ?? ''}',
      status: status == 'Open' ? 'Pending' : status,
      from: '${row['from_date'] ?? ''}',
      to: '${row['to_date'] ?? ''}',
      approver: '${row['leave_approver'] ?? ''}',
      docstatus: _int(row['docstatus']),
      employeeId: '${row['employee'] ?? ''}',
      employeeName: '${row['employee_name'] ?? ''}',
    );
  }

  RequestRecord _attendanceRequestFrom(
    Map<String, dynamic> row, {
    String approver = '',
  }) {
    final docstatus = _int(row['docstatus']);
    return RequestRecord(
      id: '${row['name'] ?? ''}',
      category: 'Attendance',
      title: '${row['reason'] ?? 'Attendance request'}',
      detail: '${row['explanation'] ?? row['employee_name'] ?? ''}',
      status: docstatus == 1
          ? 'Approved'
          : docstatus == 2
              ? 'Rejected'
              : 'Pending',
      from: '${row['from_date'] ?? ''}',
      to: '${row['to_date'] ?? ''}',
      approver: approver,
      docstatus: docstatus,
      employeeId: '${row['employee'] ?? ''}',
      employeeName: '${row['employee_name'] ?? ''}',
    );
  }

  RequestRecord _expenseFrom(Map<String, dynamic> row) {
    final approval = '${row['approval_status'] ?? 'Draft'}';
    return RequestRecord(
      id: '${row['name'] ?? ''}',
      category: 'Expense',
      title: 'Expense ${HrFormat.money(_num(row['total_claimed_amount']))}',
      detail: '${row['remark'] ?? row['employee_name'] ?? 'Expense claim'}',
      status: approval == 'Draft' ? 'Pending' : approval,
      from: '${row['posting_date'] ?? ''}',
      to: '${row['posting_date'] ?? ''}',
      approver: '${row['expense_approver'] ?? ''}',
      docstatus: _int(row['docstatus']),
      employeeId: '${row['employee'] ?? ''}',
      employeeName: '${row['employee_name'] ?? ''}',
    );
  }

  List<SalaryLine> _lines(dynamic rows) {
    if (rows is! List) return [];
    return rows.whereType<Map>().map((row) {
      return SalaryLine(
        label: '${row['salary_component'] ?? ''}',
        amount: _num(row['amount']),
        yearToDate: _num(row['year_to_date']),
      );
    }).toList();
  }

  double _num(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  int _int(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  String _strip(String value) {
    return value.replaceAll(RegExp(r'<[^>]*>'), ' ').trim();
  }
}
