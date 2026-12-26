import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shakti_hormann_hr/core/theme/hr_palette.dart';
import 'package:shakti_hormann_hr/features/approvals/domain/approval_usecases.dart';
import 'package:shakti_hormann_hr/features/approvals/presentation/approvals_view.dart';
import 'package:shakti_hormann_hr/features/auth/domain/entities/session_user.dart';
import 'package:shakti_hormann_hr/features/hr/domain/entities/hr_models.dart';

void main() {
  const user = SessionUser(
    userId: 'approver@example.com',
    userName: 'approver',
    email: 'approver@example.com',
    employeeId: 'EMP-1',
    employeeName: 'Approver',
    firstName: 'Approver',
    designation: 'Manager',
    department: 'HR',
    company: 'SH',
    dateOfJoining: '',
    holidayList: '',
    defaultShift: '',
    leaveApprover: 'approver@example.com',
    expenseApprover: 'approver@example.com',
  );

  RequestRecord request(String approver) => RequestRecord(
        id: 'REQ-1',
        category: 'Leave',
        title: 'Leave',
        detail: '',
        status: 'Pending',
        from: '2026-12-24',
        to: '2026-12-24',
        approver: approver,
        docstatus: 0,
      );

  test('allows approve and reject when the pending approver is the logged-in user',
      () {
    expect(ApprovalUseCases.canDecide(user, request('approver@example.com')),
        isTrue);
    expect(ApprovalUseCases.canDecide(user, request('EMP-1')), isTrue);
  });

  test('hides approve and reject when another employee is the pending approver',
      () {
    expect(
      ApprovalUseCases.canDecide(user, request('other@example.com')),
      isFalse,
    );
    expect(ApprovalUseCases.canDecide(user, request('')), isFalse);
  });

  testWidgets('shows Approve and Reject only for the pending approver',
      (tester) async {
    Future<void> pump(SessionUser current) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: ApprovalsView.rows(
                palette: const HrPalette(dark: false),
                records: [request('approver@example.com')],
                tab: 'Leave',
                user: current,
                onOpen: (_) {},
                onDecide: (_, __) {},
              ),
            ),
          ),
        ),
      );
    }

    await pump(user);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);

    await pump(
      const SessionUser(
        userId: 'employee@example.com',
        userName: 'employee',
        email: 'employee@example.com',
        employeeId: 'EMP-2',
        employeeName: 'Employee',
        firstName: 'Employee',
        designation: 'Staff',
        department: 'HR',
        company: 'SH',
        dateOfJoining: '',
        holidayList: '',
        defaultShift: '',
        leaveApprover: 'approver@example.com',
        expenseApprover: 'approver@example.com',
      ),
    );
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Reject'), findsNothing);
  });
}
