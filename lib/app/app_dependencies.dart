import '../core/network/frappe_client.dart';
import '../core/storage/session_storage.dart';
import '../features/approvals/data/approval_repository_impl.dart';
import '../features/approvals/domain/approval_usecases.dart';
import '../features/attendance/data/attendance_repository_impl.dart';
import '../features/attendance/domain/attendance_usecases.dart';
import '../features/auth/data/auth_repository_impl.dart';
import '../features/auth/domain/auth_usecases.dart';
import '../features/checkin/data/checkin_repository_impl.dart';
import '../features/checkin/domain/checkin_usecases.dart';
import '../features/dashboard/data/dashboard_repository_impl.dart';
import '../features/dashboard/domain/dashboard_usecases.dart';
import '../features/expenses/data/expense_repository_impl.dart';
import '../features/expenses/domain/expense_usecases.dart';
import '../features/holidays/data/holiday_repository_impl.dart';
import '../features/holidays/domain/holiday_usecases.dart';
import '../features/hr/data/hr_repository_impl.dart';
import '../features/leave/data/leave_repository_impl.dart';
import '../features/leave/domain/leave_usecases.dart';
import '../features/notifications/data/notification_repository_impl.dart';
import '../features/notifications/domain/notification_usecases.dart';
import '../features/profile/data/profile_repository_impl.dart';
import '../features/profile/domain/profile_usecases.dart';
import '../features/salary/data/salary_repository_impl.dart';
import '../features/salary/domain/salary_usecases.dart';
import '../features/sales_checkin/data/sales_checkin_repository_impl.dart';
import '../features/sales_checkin/domain/sales_checkin_usecases.dart';

class AppDependencies {
  AppDependencies({
    FrappeClient? client,
    SessionStorage? storage,
  })  : client = client ?? FrappeClient(),
        storage = storage ?? SessionStorage() {
    final api = this.client;
    final session = this.storage;
    hr = HrRepositoryImpl(api);
    auth = AuthUseCases(
      AuthRepositoryImpl(client: api, storage: session),
    );
    leave = LeaveUseCases(LeaveRepositoryImpl(hr));
    attendance = AttendanceUseCases(AttendanceRepositoryImpl(hr));
    expenses = ExpenseUseCases(ExpenseRepositoryImpl(hr));
    salary = SalaryUseCases(SalaryRepositoryImpl(hr));
    checkin = CheckinUseCases(CheckinRepositoryImpl(hr));
    holidays = HolidayUseCases(HolidayRepositoryImpl(hr));
    notifications = NotificationUseCases(NotificationRepositoryImpl(hr));
    approvals = ApprovalUseCases(ApprovalRepositoryImpl(hr));
    dashboard = DashboardUseCases(DashboardRepositoryImpl(hr));
    profile = ProfileUseCases(ProfileRepositoryImpl(hr));
    salesCheckin = SalesCheckinUseCases(SalesCheckinRepositoryImpl(api));
  }

  final FrappeClient client;
  final SessionStorage storage;
  late final HrRepositoryImpl hr;
  late final AuthUseCases auth;
  late final LeaveUseCases leave;
  late final AttendanceUseCases attendance;
  late final ExpenseUseCases expenses;
  late final SalaryUseCases salary;
  late final CheckinUseCases checkin;
  late final HolidayUseCases holidays;
  late final NotificationUseCases notifications;
  late final ApprovalUseCases approvals;
  late final DashboardUseCases dashboard;
  late final ProfileUseCases profile;
  late final SalesCheckinUseCases salesCheckin;
}
