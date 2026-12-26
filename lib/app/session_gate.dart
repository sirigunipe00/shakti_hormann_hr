import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_colors.dart';
import '../features/auth/domain/entities/session_user.dart';
import '../features/auth/presentation/auth_cubit.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/hr/presentation/hr_cubit.dart';
import '../features/hr/presentation/hr_shell.dart';
import 'app_dependencies.dart';

class SessionGate extends StatelessWidget {
  const SessionGate({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.restoring && state.user == null) {
          return const Scaffold(
            backgroundColor: AppColors.pageOutside,
            body: Center(
              child: Text(
                'Loading',
                style: TextStyle(color: AppColors.navy, fontSize: 16),
              ),
            ),
          );
        }
        final user = state.user;
        if (user == null) return const LoginScreen();
        return _LoggedInShell(user: user, dependencies: dependencies);
      },
    );
  }
}

class _LoggedInShell extends StatelessWidget {
  const _LoggedInShell({
    required this.user,
    required this.dependencies,
  });

  final SessionUser user;
  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(user.employeeId),
      create: (_) => HrCubit(
        user: user,
        leaveUseCases: dependencies.leave,
        attendanceUseCases: dependencies.attendance,
        expenseUseCases: dependencies.expenses,
        salaryUseCases: dependencies.salary,
        checkinUseCases: dependencies.checkin,
        holidayUseCases: dependencies.holidays,
        notificationUseCases: dependencies.notifications,
        approvalUseCases: dependencies.approvals,
        dashboardUseCases: dependencies.dashboard,
        profileUseCases: dependencies.profile,
        salesCheckinUseCases: dependencies.salesCheckin,
      ),
      child: HrShell(user: user),
    );
  }
}
