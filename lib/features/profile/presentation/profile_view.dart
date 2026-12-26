import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../auth/domain/entities/session_user.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.palette,
    required this.user,
    required this.shiftLabel,
    required this.dark,
    required this.loading,
    required this.message,
    required this.onRefresh,
    required this.onToggleDark,
    required this.onLogout,
  });

  final HrPalette palette;
  final SessionUser user;
  final String shiftLabel;
  final bool dark;
  final bool loading;
  final String message;
  final Future<void> Function() onRefresh;
  final VoidCallback onToggleDark;
  final VoidCallback onLogout;

  static const _navyDeep = Color(0xFF14213A);
  static const _navySoft = Color(0xFF2A528C);

  String get _displayName =>
      user.employeeName.isEmpty ? user.userName : user.employeeName;

  String get _initial {
    final source = _displayName.trim();
    if (source.isEmpty) return 'H';
    return source.substring(0, 1).toUpperCase();
  }

  String get _chip {
    if (user.company.isNotEmpty) return user.company;
    if (user.designation.isNotEmpty) return user.designation;
    return 'Hörmann HR';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _header(context),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.navy,
            onRefresh: onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: _content(context),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navyDeep, AppColors.navy, _navySoft],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -140,
            right: -120,
            child: _circle(380, Colors.white.withOpacity(0.04)),
          ),
          Positioned(
            top: -100,
            right: -80,
            child: _circle(280, Colors.white.withOpacity(0.05)),
          ),
          Positioned(
            top: -60,
            right: -40,
            child: _circle(180, Colors.white.withOpacity(0.06)),
          ),
          Positioned(
            top: -140,
            right: -120,
            child: _ring(380, Colors.white.withOpacity(0.07)),
          ),
          Positioned(
            top: -100,
            right: -80,
            child: _ring(280, Colors.white.withOpacity(0.08)),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 28),
              child: Column(
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/hormann_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                        semanticLabel: 'Hörmann',
                      ),
                      const Expanded(
                        child: Text(
                          'Profile',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      // Semantics(
                      //   label: 'Refresh',
                      //   button: true,
                      //   child: SizedBox(
                      //     width: 44,
                      //     height: 44,
                      //     child: GestureDetector(
                      //       behavior: HitTestBehavior.opaque,
                      //       onTap: loading ? null : onRefresh,
                      //       child: const Center(
                      //         child: StrokeIcon(
                      //           AppIcons.refresh,
                      //           color: Colors.white,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white,
                      child: Text(
                        _initial,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _displayName.isEmpty ? 'Not set' : _displayName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.25),
                      ),
                    ),
                    child: Text(
                      _chip,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final joining = user.dateOfJoining.isEmpty
        ? 'Not set'
        : HrFormat.longDate(user.dateOfJoining);
    final email = user.email.isEmpty ? 'Not set' : user.email;
    final userName = user.userName.isEmpty ? 'Not set' : user.userName;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACCOUNT DETAILS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: palette.mut,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: dark ? palette.bg : AppColors.pageOutside,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: dark ? const Color(0xFF2A3548) : const Color(0xFFD5DBE3),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                _infoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Full Name',
                  value: _displayName.isEmpty ? 'Not set' : _displayName,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.badge_outlined,
                  label: 'User name',
                  value: userName,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email / Username',
                  value: email,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.domain_rounded,
                  label: 'Organization',
                  value: user.company.isEmpty ? 'Not set' : user.company,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.badge_outlined,
                  label: 'Employee ID',
                  value: user.employeeId.isEmpty ? 'Not set' : user.employeeId,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.event_outlined,
                  label: 'Joining date',
                  value: joining,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.schedule_outlined,
                  label: 'Shift',
                  value: shiftLabel.isEmpty ? 'Shift not assigned' : shiftLabel,
                ),
                _divider(),
                _infoRow(
                  icon: Icons.info_outline_rounded,
                  label: 'App Version',
                  value: '1.0.0 (1)',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: dark ? palette.bg : AppColors.pageOutside,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: dark ? const Color(0xFF2A3548) : const Color(0xFFD5DBE3),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.navy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.dark_mode_outlined,
                    color: AppColors.navy,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Dark mode',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.ink,
                    ),
                  ),
                ),
                Semantics(
                  label: 'Dark mode',
                  toggled: dark,
                  child: GestureDetector(
                    onTap: onToggleDark,
                    child: SizedBox(
                      width: 60,
                      height: 44,
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 30,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: dark
                                ? AppColors.orange
                                : const Color(0xFF8892A6),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          alignment: dark
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (loading) ...[
            const SizedBox(height: 12),
            Text('Loading', style: TextStyle(fontSize: 13, color: palette.mut)),
          ],
          if (message.isNotEmpty) ...[
            const SizedBox(height: 12),
            HrMessage(text: message),
          ],
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.orange.withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onLogout,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: AppColors.ctaInk,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ctaInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.navy.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.navy, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: palette.mut,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        color: dark ? const Color(0xFF2A3548) : const Color(0xFFE1E4EA),
      );

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _ring(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.2),
        ),
      );
}
