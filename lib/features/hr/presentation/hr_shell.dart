import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/utils/hr_paging.dart';
import '../../../core/widgets/hr_error_dialog.dart';
import '../../../core/widgets/hr_success_dialog.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../../icons.dart';
import '../../approvals/domain/approval_usecases.dart';
import '../../approvals/presentation/approvals_view.dart';
import '../../attendance/domain/attendance_usecases.dart';
import '../../attendance/presentation/attendance_view.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../../checkin/presentation/checkin_view.dart';
import '../../dashboard/presentation/dashboard_view.dart';
import '../../expenses/presentation/expenses_view.dart';
import '../../holidays/presentation/holidays_view.dart';
import '../../leave/presentation/leave_view.dart';
import '../../notifications/presentation/notifications_view.dart';
import '../../profile/presentation/profile_view.dart';
import '../../salary/presentation/salary_view.dart';
import '../../sales_checkin/presentation/sales_checkin_view.dart';
import '../domain/entities/hr_models.dart';
import 'home_view.dart';
import 'hr_cubit.dart';

class HrShell extends StatefulWidget {
  const HrShell({super.key, required this.user});

  final SessionUser user;

  @override
  State<HrShell> createState() => _HrShellState();
}

class _HrShellState extends State<HrShell> {
  List<String> stack = ['home'];
  String localMsg = '';
  String text = '';
  String filter = 'All';
  bool photo = false;
  String from = '';
  String to = '';
  String ff = '';
  String ft = '';
  bool dark = false;
  bool open = false;
  String type = '';
  bool half = false;
  int listPage = 0;
  String salesLogType = 'IN';
  DateTime? salesStamp;
  String? salesPhotoPath;
  double? salesLatitude;
  double? salesLongitude;
  String salesLocationLabel = 'Getting location';
  bool salesLocating = false;
  final _imagePicker = ImagePicker();

  final textController = TextEditingController();
  final scrollController = ScrollController();

  String get scr => stack.last;
  HrPalette get palette => HrPalette(dark: dark);
  Color get bg => palette.bg;
  Color get card => palette.card;
  Color get ink => palette.ink;
  Color get mut => palette.mut;
  Color get pri => palette.pri;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load('home'));
  }

  @override
  void dispose() {
    textController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _setText(String value) {
    text = value;
    if (textController.text != value) {
      textController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  Future<void> _load(String screen) async {
    final cubit = context.read<HrCubit>();
    switch (screen) {
      case 'home':
        await cubit.loadHome();
        break;
      case 'dash':
        await cubit.loadDashboard();
        break;
      case 'profile':
        await cubit.loadProfile();
        break;
      case 'leave':
      case 'new-leave':
        await cubit.loadLeave();
        break;
      case 'att':
      case 'new-att':
        await cubit.loadAttendanceRequests();
        break;
      case 'exp':
      case 'new-exp':
        await cubit.loadExpenses();
        break;
      case 'status':
        await cubit.loadAllRequests();
        break;
      case 'sum':
      case 'atd':
        await cubit.loadAttendance();
        if (screen == 'sum') await cubit.loadHolidays();
        break;
      case 'rec':
        final selected = cubit.state.selectedAttendance;
        if (selected != null) await cubit.loadAttendanceDetail(selected.id);
        break;
      case 'log':
        await cubit.loadCheckins();
        break;
      case 'appr':
        await cubit.loadApprovals();
        break;
      case 'hol':
        await cubit.loadHolidays();
        break;
      case 'pay':
        await cubit.loadSalary();
        final slip = _selectedSlip(cubit.state);
        if (slip != null) await cubit.loadSalaryDetail(slip.id);
        break;
      case 'notes':
        await cubit.loadNotifications();
        break;
      case 'track':
        await _reloadTrackedRequest(cubit);
        break;
      case 'sales':
        await cubit.loadCheckins();
        await _loadSalesLocation();
        if (!mounted) return;
        _syncSalesMode(cubit.state);
        break;
    }
  }

  Future<void> _reloadTrackedRequest(HrCubit cubit) async {
    final selected = cubit.state.selectedRequest;
    final source = stack.length > 1 ? stack[stack.length - 2] : 'status';
    if (source != 'track') {
      await _load(source);
    } else {
      await cubit.loadAllRequests();
    }
    if (selected == null) return;
    for (final item in [
      ...cubit.state.requests,
      ...cubit.state.approvals,
    ]) {
      if (item.id == selected.id) {
        cubit.selectRequest(item);
        return;
      }
    }
  }

  Future<void> _refresh() => _load(scr);

  void go(String screen) {
    setState(() {
      stack = [...stack, screen];
      localMsg = '';
      _setText('');
      filter = 'All';
      photo = false;
      from = '';
      to = '';
      ff = '';
      ft = '';
      open = false;
      type = '';
      half = false;
      if (_pagedListFor(screen)) listPage = 0;
      if (screen == 'sales') _resetSales();
    });
    context.read<HrCubit>().clearMessage();
    _resetScroll();
    _load(screen);
  }

  void root(String screen) {
    setState(() {
      stack = [screen];
      localMsg = '';
    });
    context.read<HrCubit>().clearMessage();
    _resetScroll();
    _load(screen);
  }

  void back() {
    if (open) {
      setState(() => open = false);
      return;
    }
    if (stack.length > 1) {
      setState(() {
        stack = stack.sublist(0, stack.length - 1);
        localMsg = '';
      });
      context.read<HrCubit>().clearMessage();
      _resetScroll();
      _load(stack.last);
    }
  }

  void _resetScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) scrollController.jumpTo(0);
    });
  }

  Future<void> pickDate(String current, ValueChanged<String> onPicked) async {
    DateTime initial = DateTime.now();
    if (current.isNotEmpty) {
      initial = DateTime.tryParse(current) ?? initial;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.navy,
              onPrimary: Colors.white,
              surface: card,
              onSurface: ink,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => onPicked(HrFormat.isoDate(picked)));
    }
  }

  bool get isRoot => ['home', 'dash', 'profile'].contains(scr);

  String title(HrState state) {
    switch (scr) {
      case 'dash':
        return 'Dashboard';
      case 'profile':
        return 'Profile';
      case 'leave':
        return 'Leave requests';
      case 'att':
        return 'Attendance requests';
      case 'exp':
        return 'Expenses';
      case 'status':
      case 'track':
        return 'Request status';
      case 'new-leave':
        return 'New leave request';
      case 'new-att':
        return 'New attendance request';
      case 'new-exp':
        return 'Create expense';
      case 'sum':
        return 'Monthly Attendance Summary';
      case 'atd':
        return 'Attendance';
      case 'rec':
        return state.selectedAttendance?.id ?? 'Attendance';
      case 'log':
        return 'Employee check-ins';
      case 'appr':
        return 'Pending approvals';
      case 'sales':
        return HomeView.tileLabel(
          'Check-in',
          'sales',
          widget.user.designation,
        );
      case 'hol':
        return 'Holiday calendar';
      case 'pay':
        return 'Salary slips';
      case 'notes':
        return 'Notifications';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = stack.length > 1 || open;
    return BlocListener<HrCubit, HrState>(
      listenWhen: (previous, current) =>
          current.error.isNotEmpty && previous.error != current.error,
      listener: (context, state) async {
        await showHrErrorDialog(context, state.error);
        if (context.mounted) {
          context.read<HrCubit>().clearError();
        }
      },
      child: PopScope(
        canPop: !canPop,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) back();
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: scr == 'profile'
              ? const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                  systemNavigationBarColor: AppColors.pageOutside,
                  systemNavigationBarIconBrightness: Brightness.dark,
                )
              : const SystemUiOverlayStyle(
                  statusBarColor: AppColors.pageOutside,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                  systemNavigationBarColor: AppColors.pageOutside,
                  systemNavigationBarIconBrightness: Brightness.dark,
                ),
          child: Scaffold(
            backgroundColor:
                scr == 'profile' ? AppColors.navy : AppColors.pageOutside,
            body: scr == 'profile'
                ? _profileScaffold()
                : SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: ColoredBox(
                          color: bg,
                          child: DefaultTextStyle(
                            style: TextStyle(
                              color: ink,
                              fontSize: 16,
                              fontFamily: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.fontFamily,
                              height: 1.2,
                            ),
                            child: BlocBuilder<HrCubit, HrState>(
                              builder: (context, state) {
                                return Stack(
                                  children: [
                                    Column(
                                      children: [
                                        _header(state),
                                        Expanded(child: _content(state)),
                                        if (_cta(state).isNotEmpty)
                                          _ctaBar(state),
                                        HrBottomNav(
                                          palette: palette,
                                          current: stack.first,
                                          onSelect: root,
                                        ),
                                      ],
                                    ),
                                    if (open && _canFilter) _filterDialog(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _profileScaffold() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ColoredBox(
          color: bg,
          child: DefaultTextStyle(
            style: TextStyle(
              color: ink,
              fontSize: 16,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              height: 1.2,
            ),
            child: BlocBuilder<HrCubit, HrState>(
              builder: (context, state) {
                final message = localMsg.isNotEmpty ? localMsg : state.message;
                return Column(
                  children: [
                    Expanded(
                      child: ProfileView(
                        palette: palette,
                        user: widget.user,
                        shiftLabel: state.shiftLabel,
                        dark: dark,
                        loading: state.loading,
                        message: message,
                        onRefresh: _refresh,
                        onToggleDark: () => setState(() => dark = !dark),
                        onLogout: () => context.read<AuthCubit>().logout(),
                      ),
                    ),
                    HrBottomNav(
                      palette: palette,
                      current: stack.first,
                      onSelect: root,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(HrState state) {
    final showBell = scr != 'notes';
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      color: AppColors.navy,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (!isRoot)
            Semantics(
              label: 'Back',
              button: true,
              child: SizedBox(
                width: 44,
                height: 44,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: back,
                  child: const Center(
                    child: Text(
                      '‹',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        height: 1,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: scr == 'home'
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      'assets/hormann_logo.png',
                      height: 38,
                      fit: BoxFit.contain,
                      semanticLabel: 'Hörmann',
                    ),
                  )
                : Text(
                    title(state),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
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
          //       onTap: state.loading ? null : _refresh,
          //       child: const Center(
          //         child: StrokeIcon(AppIcons.refresh, color: Colors.white),
          //       ),
          //     ),
          //   ),
          // ),
          if (showBell)
            Semantics(
              label: 'Notifications',
              button: true,
              child: SizedBox(
                width: 44,
                height: 44,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => go('notes'),
                  child: const Center(
                    child: StrokeIcon(AppIcons.bell, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool get _canFilter =>
      ['leave', 'att', 'exp', 'status', 'atd', 'log'].contains(scr);

  bool get _pagedList => _pagedListFor(scr);

  bool _pagedListFor(String screen) =>
      ['leave', 'att', 'exp', 'atd', 'log'].contains(screen);

  void _resetListPage() => listPage = 0;

  void _goListPage(int page, int total) {
    setState(() => listPage = HrPaging.clampPage(page, total));
    _resetScroll();
  }

  Widget _content(HrState state) {
    final children = <Widget>[];
    final hero = _heroData(state);
    if (hero != null) children.add(HrHero(title: hero.$1, subtitle: hero.$2));
    if (scr == 'dash') {
      children.add(HrDonut(palette: palette, percent: state.attendancePercent));
    }
    if (scr != 'sales') {
      children.add(
        HrStatsGrid(
          palette: palette,
          stats: _stats(state),
          cols: _statCols(),
        ),
      );
    }
    if (scr == 'home') {
      children.add(
        HomeView.pendingBanner(
          pendingCount: state.pendingCount,
          onReview: () => go('appr'),
        ),
      );
    }
    if (scr != 'sales') children.add(_tilesGrid());
    if (scr == 'sum') children.addAll(_summarySections(state));
    final listCount = _listCount(state);
    if (listCount != null || _canFilter) {
      children.add(_listToolbar(state, listCount));
    }
    if (scr != 'sales') {
      children.add(_chipsGrid());
      children.add(_fieldsGrid(state));
    }
    final note = _note;
    if (note.isNotEmpty) {
      children.add(Text(note, style: TextStyle(fontSize: 13, color: mut)));
    }
    if (state.loading) {
      children.add(Text('Loading', style: TextStyle(fontSize: 13, color: mut)));
    }
    children.addAll(_rows(state));
    if (scr == 'profile') children.add(_darkMode());
    final message = localMsg.isNotEmpty ? localMsg : state.message;
    if (message.isNotEmpty) children.add(HrMessage(text: message));
    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: _refresh,
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: scr == 'sales'
            ? const EdgeInsets.fromLTRB(16, 12, 16, 16)
            : const EdgeInsets.all(16),
        children: withGap(children),
      ),
    );
  }

  (String, String)? _heroData(HrState state) {
    switch (scr) {
      case 'home':
        return (
          'Hello, ${widget.user.employeeName}',
          '${widget.user.designation}, ${widget.user.employeeId}. ${HrFormat.greetingDate(DateTime.now())}',
        );
      case 'profile':
        return (widget.user.employeeName, widget.user.designation);
      case 'track':
        final request = state.selectedRequest;
        if (request == null) return ('Request', 'No request selected');
        return (
          request.title,
          '${HrFormat.span(request.from, request.to)}, ${request.detail}',
        );
      case 'rec':
        final record = state.selectedAttendance;
        if (record == null) return ('Attendance', 'No record selected');
        return (
          record.status,
          'Attendance on ${HrFormat.displayDate(record.date)}'
        );
      case 'pay':
        final slip = _selectedSlip(state);
        if (slip == null) {
          return ('Slip not ready', _payPeriodLabel());
        }
        return ('${HrFormat.money(slip.netPay)} net pay', _payPeriodLabel());
      default:
        return null;
    }
  }

  int _statCols() {
    if (scr == 'home' ||
        scr == 'dash' ||
        scr == 'leave' ||
        scr == 'att' ||
        scr == 'exp' ||
        scr == 'appr') {
      return 2;
    }
    return 3;
  }

  List<(String, String, Color)> _stats(HrState state) {
    int count(Iterable<RequestRecord> items, String st) =>
        items.where((r) => r.status == st).length;

    switch (scr) {
      case 'home':
        return [
          ('Check-in', state.checkIn, pri),
          ('Check-out', state.checkOut, pri),
        ];
      case 'dash':
        return [
          ('Present', '${state.presentCount}', pri),
          ('Absent', '${state.absentCount}', pri),
          ('Half-day', '${state.halfDayCount}', pri),
          ('Leaves left', _balanceLabel(state.leaveBalance), pri),
        ];
      case 'leave':
      case 'att':
      case 'exp':
      case 'status':
        final category = {
          'leave': 'Leave',
          'att': 'Attendance',
          'exp': 'Expense',
        }[scr];
        final all = state.requests
            .where(
              (r) =>
                  (category == null || r.category == category) &&
                  (ff.isEmpty || r.to.compareTo(ff) >= 0) &&
                  (ft.isEmpty || r.from.compareTo(ft) <= 0),
            )
            .toList();
        if (scr == 'leave') {
          final taken = all.where((r) => r.status == 'Approved').fold<int>(
            0,
            (total, r) {
              final start = DateTime.tryParse(r.from);
              final end = DateTime.tryParse(r.to);
              if (start == null || end == null) return total;
              return total + end.difference(start).inDays + 1;
            },
          );
          return [
            ('Total leave balance', _balanceLabel(state.leaveBalance), pri),
            ('Pending approval', '${count(all, 'Pending')}', pri),
            ('Leaves taken (days)', '$taken', pri),
            ('Rejected', '${count(all, 'Rejected')}', pri),
          ];
        }
        if (scr == 'att' || scr == 'exp') {
          return [
            ('All requests', '${all.length}', pri),
            ('Pending', '${count(all, 'Pending')}', pri),
            ('Approved', '${count(all, 'Approved')}', pri),
            ('Rejected', '${count(all, 'Rejected')}', pri),
          ];
        }
        return [];
      case 'sum':
        final days = _summaryDays(state);
        int n(String code) => days.where((d) => d.$2 == code).length;
        final now = DateTime.now();
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
        return [
          ('Number of Days', '$daysInMonth', const Color(0xFF1D74F5)),
          ('Total Present', '${n('P')}', const Color(0xFF14A89C)),
          ('Total Halfday', '${n('HD')}', const Color(0xFFD98A00)),
          ('Total Absent', '${n('A')}', const Color(0xFFE5484D)),
          ('Total Leaves', '${n('L')}', const Color(0xFF3B6BE0)),
          ('Total WFH', '${n('WFH')}', const Color(0xFF7C3AED)),
        ];
      case 'appr':
        int pend(String? t) =>
            state.approvals.where((r) => t == null || r.category == t).length;
        return [
          ('All pending', '${pend(null)}', pri),
          ('Attendance', '${pend('Attendance')}', pri),
          ('Leave', '${pend('Leave')}', pri),
          ('Expense', '${pend('Expense')}', pri),
        ];
      default:
        return [];
    }
  }

  String _balanceLabel(double value) {
    if (value == value.roundToDouble()) return '${value.round()}';
    return value.toStringAsFixed(1);
  }

  Widget _tilesGrid() {
    if (scr != 'home') return const SizedBox.shrink();
    const tiles = HomeView.tiles;
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 3) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(
                  child: HomeView.tile(
                    palette: palette,
                    label: HomeView.tileLabel(
                      tiles[i + c].$1,
                      tiles[i + c].$2,
                      widget.user.designation,
                    ),
                    index: i + c,
                    onTap: () => go(tiles[i + c].$2),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  List<(String, String, Color)> _summaryDays(HrState state) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final attendanceByDate = {
      for (final row in state.attendance) row.date: row.status,
    };
    final holidaysByDate = {
      for (final row in state.holidays) row.date: row,
    };

    Color color(String c) {
      switch (c) {
        case 'P':
          return const Color(0xFF2E9E55);
        case 'A':
          return const Color(0xFFE5484D);
        case 'HD':
          return const Color(0xFFD98A00);
        case 'L':
          return const Color(0xFFE5677A);
        case 'WFH':
          return const Color(0xFF7C3AED);
        case 'H':
          return const Color(0xFFB45309);
        default:
          return mut;
      }
    }

    String codeFor(String status) {
      switch (status) {
        case 'Present':
          return 'P';
        case 'Absent':
          return 'A';
        case 'Half Day':
          return 'HD';
        case 'On Leave':
          return 'L';
        case 'Work From Home':
          return 'WFH';
        default:
          return '-';
      }
    }

    final days = <(String, String, Color)>[];
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(now.year, now.month, d);
      final iso = HrFormat.isoDate(date);
      final holiday = holidaysByDate[iso];
      String code;
      if (holiday != null && holiday.weeklyOff) {
        code = 'WO';
      } else if (holiday != null) {
        code = 'H';
      } else if (attendanceByDate.containsKey(iso)) {
        code = codeFor(attendanceByDate[iso]!);
      } else if (date.isAfter(DateTime(now.year, now.month, now.day))) {
        code = '-';
      } else {
        code = '-';
      }
      days.add((d.toString().padLeft(2, '0'), code, color(code)));
    }
    return days;
  }

  List<Widget> _summarySections(HrState state) {
    const legend = [
      ('P - Present', Color(0xFF2E9E55)),
      ('A - Absent', Color(0xFFE5484D)),
      ('HD - Half Day', Color(0xFFD98A00)),
      ('L - Leave', Color(0xFFE5677A)),
      ('WFH - Work From Home', Color(0xFF7C3AED)),
      ('H - Holiday', Color(0xFFB45309)),
      ('WO - Week Off', null),
    ];
    final days = _summaryDays(state);
    final gridRows = <Widget>[];
    for (var i = 0; i < days.length; i += 7) {
      if (gridRows.isNotEmpty) gridRows.add(const SizedBox(height: 8));
      gridRows.add(
        Row(
          children: [
            for (var c = 0; c < 7; c++) ...[
              if (c > 0) const SizedBox(width: 6),
              Expanded(
                child: i + c < days.length
                    ? Column(
                        children: [
                          Text(
                            days[i + c].$1,
                            style: TextStyle(color: mut, fontSize: 12),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              days[i + c].$2,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: days[i + c].$3,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(),
              ),
            ],
          ],
        ),
      );
    }

    return [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'Attendance Legend',
          style:
              TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink),
        ),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 8,
        children: [
          for (final item in legend)
            Text(
              item.$1,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: item.$2 ?? mut,
              ),
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Day-wise Details',
          style:
              TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink),
        ),
      ),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: gridRows),
      ),
    ];
  }

  String _countLabel(int count) {
    if (scr == 'hol') return count == 1 ? '1 Holiday' : '$count Holidays';
    return count == 1 ? '1 record' : '$count records';
  }

  String _pagedCountLabel(int total) {
    return HrPaging.rangeLabel(total, listPage);
  }

  List<RequestRecord> _visibleRequests(HrState state) {
    final category = {
      'leave': 'Leave',
      'att': 'Attendance',
      'exp': 'Expense',
    }[scr];
    return state.requests
        .where(
          (r) =>
              (category == null || r.category == category) &&
              (ff.isEmpty || r.to.compareTo(ff) >= 0) &&
              (ft.isEmpty || r.from.compareTo(ft) <= 0) &&
              (filter == 'All' || r.status == filter),
        )
        .toList();
  }

  int? _listCount(HrState state) {
    switch (scr) {
      case 'leave':
      case 'att':
      case 'exp':
      case 'status':
        return _visibleRequests(state).length;
      case 'atd':
        return AttendanceView.matching(
          records: state.attendance,
          filter: filter,
          from: ff,
          to: ft,
        ).length;
      case 'log':
        return CheckinView.visibleCount(
          records: state.checkins,
          from: ff,
          to: ft,
        );
      case 'appr':
        return ApprovalsView.visibleCount(state.approvals, _approvalTab);
      case 'hol':
        return HolidaysView.visibleCount(state.holidays);
      case 'notes':
        return state.notifications.length;
      default:
        return null;
    }
  }

  Widget _listToolbar(HrState state, int? count) {
    final dates = scr == 'atd' ? AttendanceView.selectedDates(ff, ft) : '';
    if (_pagedList && count != null) {
      return Row(
        children: [
          Expanded(
            child: dates.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    dates,
                    style: TextStyle(fontSize: 13, color: mut),
                  ),
          ),
          Text(
            _pagedCountLabel(count),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: mut,
            ),
          ),
          _pageArrows(count),
          if (_canFilter) _filterButton(),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: count == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 4, right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _countLabel(count),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      if (dates.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          dates,
                          style: TextStyle(fontSize: 13, color: mut),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
        if (_canFilter) _filterButton(),
      ],
    );
  }

  Widget _pageArrows(int total) {
    final page = HrPaging.clampPage(listPage, total);
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Row(
        children: [
          _pageArrow(
            icon: Icons.chevron_left,
            label: 'Previous records',
            enabled: HrPaging.hasPrevious(page),
            onTap: () => _goListPage(page - 1, total),
          ),
          _pageArrow(
            icon: Icons.chevron_right,
            label: 'Next records',
            enabled: HrPaging.hasNext(total, page),
            onTap: () => _goListPage(page + 1, total),
          ),
        ],
      ),
    );
  }

  Widget _pageArrow({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 36,
          height: 44,
          child: Icon(
            icon,
            size: 26,
            color: enabled ? mut : AppColors.border,
          ),
        ),
      ),
    );
  }

  Widget _filterButton() {
    final filtered =
        ff.isNotEmpty || ft.isNotEmpty || (scr == 'atd' && filter != 'All');
    return Semantics(
      label: 'Filter',
      button: true,
      child: GestureDetector(
        onTap: () => setState(() => open = !open),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: card,
            border: Border.all(color: AppColors.orange),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              StrokeIcon(AppIcons.filter,
                  size: 20, color: pri, lineJoin: false),
              if (filtered)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attendanceStatusFilter() {
    const statuses = [
      'All',
      'Present',
      'On Leave',
      'Half Day',
      'Work From Home',
      'Absent',
    ];
    return HrLabeled(
      palette: palette,
      label: 'Status',
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            for (var i = 0; i < statuses.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              GestureDetector(
                onTap: () => setState(() {
                  filter = statuses[i];
                  _resetListPage();
                }),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.centerLeft,
                  color: filter == statuses[i]
                      ? AppColors.navy.withOpacity(0.08)
                      : Colors.transparent,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          statuses[i],
                          style: TextStyle(
                            fontSize: 15,
                            color: ink,
                            fontWeight: filter == statuses[i]
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (filter == statuses[i])
                        Icon(Icons.check, size: 18, color: pri),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<String> _chipLabels() {
    if (['leave', 'att', 'exp', 'status'].contains(scr)) {
      return ['All', 'Pending', 'Approved', 'Rejected'];
    }
    if (scr == 'appr') return ['Attendance', 'Leave', 'Expense'];
    return [];
  }

  String get _approvalTab => ['Attendance', 'Leave', 'Expense'].contains(filter)
      ? filter
      : 'Attendance';

  Widget _chipsGrid() {
    final labels = _chipLabels();
    if (labels.isEmpty) return const SizedBox.shrink();
    final cols = scr == 'atd' || scr == 'appr' ? 3 : 4;
    final rows = <Widget>[];
    for (var i = 0; i < labels.length; i += cols) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 6));
      rows.add(
        Row(
          children: [
            for (var c = 0; c < cols; c++) ...[
              if (c > 0) const SizedBox(width: 6),
              Expanded(
                child: i + c < labels.length
                    ? HrChip(
                        label: labels[i + c],
                        selected: scr == 'appr'
                            ? labels[i + c] == _approvalTab
                            : filter == labels[i + c],
                        onTap: () => setState(() {
                          filter = labels[i + c];
                          _resetListPage();
                        }),
                      )
                    : const SizedBox(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _fieldsGrid(HrState state) {
    final fields = _fields(state);
    if (fields.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    var i = 0;
    while (i < fields.length) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      final field = fields[i];
      if (field.wide || i + 1 >= fields.length || fields[i + 1].wide) {
        rows.add(field.child);
        i += 1;
      } else {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: field.child),
              const SizedBox(width: 8),
              Expanded(child: fields[i + 1].child),
            ],
          ),
        );
        i += 2;
      }
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }

  List<HrField> _fields(HrState state) {
    HrField date(String label, String value, ValueChanged<String> change,
        {bool wide = false}) {
      return HrField(
        wide,
        HrLabeled(
          palette: palette,
          label: label,
          child: HrInputBox(
            palette: palette,
            onTap: () => pickDate(value, change),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    HrFormat.displayDate(value),
                    style: TextStyle(color: ink, fontSize: 16),
                  ),
                ),
                Icon(Icons.calendar_today_outlined, size: 16, color: ink),
              ],
            ),
          ),
        ),
      );
    }

    HrField input(String label, String kind, {bool wide = false}) {
      return HrField(
        wide,
        HrLabeled(
          palette: palette,
          label: label,
          child: Container(
            height: 46,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: card,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: TextField(
              controller: textController,
              keyboardType: kind == 'number'
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              style: TextStyle(color: ink, fontSize: 16),
              cursorColor: pri,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 10),
              ),
              onChanged: (value) => text = value,
            ),
          ),
        ),
      );
    }

    HrField select(
      String label,
      String value,
      List<String> options,
      ValueChanged<String> change, {
      bool wide = true,
    }) {
      final items = options.isEmpty ? [''] : options;
      return HrField(
        wide,
        HrLabeled(
          palette: palette,
          label: label,
          child: Container(
            height: 46,
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: card,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: items.contains(value) ? value : items.first,
                isExpanded: true,
                dropdownColor: card,
                icon: Icon(Icons.arrow_drop_down, color: ink),
                style: TextStyle(color: ink, fontSize: 16),
                items: [
                  for (final option in items)
                    DropdownMenuItem(value: option, child: Text(option)),
                ],
                onChanged: (next) {
                  if (next != null) setState(() => change(next));
                },
              ),
            ),
          ),
        ),
      );
    }

    if (scr == 'new-leave') {
      final types = state.leaveTypes;
      final approvers = [
        if (widget.user.leaveApprover.isNotEmpty) widget.user.leaveApprover,
      ];
      return [
        date('From date', from, (v) => from = v),
        date('To date', to, (v) => to = v),
        select(
          'Leave type',
          type.isEmpty && types.isNotEmpty ? types.first : type,
          types,
          (v) => type = v,
        ),
        select(
          'Leave approver',
          approvers.isEmpty ? '' : approvers.first,
          approvers,
          (_) {},
        ),
        input('Reason', 'text', wide: true),
        HrField(
          true,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => half = !half),
            child: Semantics(
              checked: half,
              label: 'Mark as Half Day',
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.centerLeft,
                child: Text(
                  '${half ? '☑' : '☐'} Mark as Half Day',
                  style: TextStyle(color: ink, fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      ];
    }
    if (scr == 'new-exp') {
      final options = state.expenseTypes;
      return [
        select(
          'Expense claim type',
          type.isEmpty && options.isNotEmpty ? options.first : type,
          options,
          (v) => type = v,
        ),
        date('Date', from, (v) => from = v, wide: true),
        input('Amount in ₹', 'number', wide: true),
      ];
    }
    if (scr == 'new-att') {
      const options = AttendanceUseCases.reasons;
      return [
        date('From date', from, (v) => from = v),
        date('To date', to, (v) => to = v),
        select(
          'Reason',
          type.isEmpty ? options.first : type,
          options,
          (v) => type = v,
        ),
        input('Explanation', 'text', wide: true),
      ];
    }
    if (scr == 'sales') {
      return [];
    }
    if (scr == 'pay') {
      final years = _salaryYears(state);
      final m = type.isEmpty ? HrFormat.months[DateTime.now().month - 1] : type;
      final y = from.isEmpty ? '${DateTime.now().year}' : from;
      return [
        select('Month', m, HrFormat.months, (v) {
          type = v;
          _reloadSalaryDetail();
        }, wide: false),
        select('Year', y, years, (v) {
          from = v;
          _reloadSalaryDetail();
        }, wide: false),
      ];
    }
    return [];
  }

  List<String> _salaryYears(HrState state) {
    final years = <String>{
      '${DateTime.now().year}',
      '${DateTime.now().year - 1}',
    };
    for (final slip in state.salarySlips) {
      if (slip.startDate.length >= 4) years.add(slip.startDate.substring(0, 4));
    }
    final list = years.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  String _payPeriodLabel() {
    final m = type.isEmpty ? HrFormat.months[DateTime.now().month - 1] : type;
    final y = from.isEmpty ? '${DateTime.now().year}' : from;
    return '$m $y';
  }

  Future<void> _decideApproval(RequestRecord request, bool approve) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(approve ? 'Approve request' : 'Reject request'),
          content: Text(
            approve
                ? 'Approve ${request.title} for ${request.employeeName.isEmpty ? request.id : request.employeeName}?'
                : 'Reject ${request.title} for ${request.employeeName.isEmpty ? request.id : request.employeeName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(approve ? 'Approve' : 'Reject'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    final cubit = context.read<HrCubit>();
    await cubit.decideApproval(
      request: request,
      approve: approve,
    );
    if (!mounted || cubit.state.error.isNotEmpty) return;
    final message = cubit.state.message;
    cubit.clearMessage();
    if (message.isNotEmpty) {
      await showHrSuccessDialog(context, message);
    }
    if (!mounted) return;
    if (scr == 'track') back();
  }

  Widget _approvalActions(RequestRecord request) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _decideApproval(request, false),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF8E8E7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Reject',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB3261E),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () => _decideApproval(request, true),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Approve',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ctaInk,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _reloadSalaryDetail() async {
    final cubit = context.read<HrCubit>();
    final slip = _selectedSlip(cubit.state);
    if (slip != null) await cubit.loadSalaryDetail(slip.id);
  }

  SalarySlipRecord? _selectedSlip(HrState state) {
    final monthName =
        type.isEmpty ? HrFormat.months[DateTime.now().month - 1] : type;
    final year = from.isEmpty ? '${DateTime.now().year}' : from;
    final month = HrFormat.months.indexOf(monthName) + 1;
    for (final slip in state.salarySlips) {
      final start = DateTime.tryParse(slip.startDate);
      if (start != null && start.month == month && '${start.year}' == year) {
        return slip;
      }
    }
    return null;
  }

  String get _note {
    if (scr == 'new-leave' || scr == 'new-att') {
      return 'Your request will be sent to your reporting manager.';
    }
    return '';
  }

  Widget _requestRow(RequestRecord request) {
    return HrRow(
      palette: palette,
      title: request.title,
      detail: '${HrFormat.span(request.from, request.to)}, ${request.detail}',
      status: request.status,
      onTap: () {
        context.read<HrCubit>().selectRequest(request);
        go('track');
      },
    );
  }

  List<Widget> _rows(HrState state) {
    switch (scr) {
      case 'dash':
        return DashboardView.rows(
          palette: palette,
          holiday: state.nextHoliday,
          onStatus: () => go('status'),
          onHoliday: () => go('hol'),
        );
      case 'leave':
      case 'att':
      case 'exp':
      case 'status':
        final list = _visibleRequests(state);
        final pageList =
            scr == 'status' ? list : HrPaging.pageItems(list, listPage);
        void open(RequestRecord request) {
          context.read<HrCubit>().selectRequest(request);
          go('track');
        }
        if (scr == 'leave') {
          return LeaveView.rows(
            palette: palette,
            records: pageList,
            onOpen: open,
          );
        }
        if (scr == 'exp') {
          return ExpensesView.rows(
            palette: palette,
            records: pageList,
            onOpen: open,
          );
        }
        if (pageList.isEmpty) {
          return [
            HrRow(
              palette: palette,
              title: 'No requests found',
              detail: 'Change the dates or status',
            ),
          ];
        }
        return pageList.map(_requestRow).toList();
      case 'track':
        final request = state.selectedRequest;
        if (request == null) {
          return [
            HrRow(
              palette: palette,
              title: 'No request selected',
              detail: 'Go back and choose a request',
            ),
          ];
        }
        return [
          HrRow(
            palette: palette,
            title: 'Submitted',
            detail: request.approver.isEmpty
                ? 'Document ${request.id}'
                : 'Sent to ${request.approver}',
            status: 'Done',
          ),
          HrRow(
            palette: palette,
            title: 'Manager review',
            detail: request.status == 'Pending'
                ? 'Waiting for a decision'
                : 'Reviewed',
            status: request.status,
          ),
          if (ApprovalUseCases.canDecide(widget.user, request))
            _approvalActions(request),
        ];
      case 'atd':
        return AttendanceView.rows(
          palette: palette,
          records: HrPaging.pageItems(
            AttendanceView.matching(
              records: state.attendance,
              filter: filter,
              from: ff,
              to: ft,
            ),
            listPage,
          ),
          filter: 'All',
          from: '',
          to: '',
          employeeName: widget.user.employeeName,
          onOpen: (record) {
            context.read<HrCubit>().selectAttendance(record);
            go('rec');
          },
        );
      case 'rec':
        return AttendanceView.detailRows(
          palette: palette,
          record: state.selectedAttendance,
          user: widget.user,
        );
      case 'log':
        return CheckinView.rows(
          palette: palette,
          records: state.checkins,
          from: ff,
          to: ft,
          dates: HrPaging.pageItems(
            CheckinView.visibleDates(
              records: state.checkins,
              from: ff,
              to: ft,
            ),
            listPage,
          ),
        );
      case 'appr':
        return ApprovalsView.rows(
          palette: palette,
          records: state.approvals,
          tab: _approvalTab,
          user: widget.user,
          onOpen: (request) {
            context.read<HrCubit>().selectRequest(request);
            go('track');
          },
          onDecide: (request, approve) => _decideApproval(request, approve),
        );
      case 'sales':
        return [
          SalesCheckinView(
            palette: palette,
            user: widget.user,
            logType: salesLogType,
            stampedAt: salesStamp,
            photoPath: salesPhotoPath,
            latitude: salesLatitude,
            longitude: salesLongitude,
            locationLabel: salesLocationLabel,
            locating: salesLocating,
            dayComplete: _salesDayComplete(state),
            checkIn: _todaySalesLog(state, 'IN'),
            checkOut: _todaySalesLog(state, 'OUT'),
            onSelectLogType: _selectSalesLogType,
            onCapturePhoto: _captureSalesPhoto,
            onRefreshLocation: _loadSalesLocation,
          ),
        ];
      case 'hol':
        return [
          HolidaysCalendar(palette: palette, holidays: state.holidays),
        ];
      case 'pay':
        return SalaryView.rows(
          palette: palette,
          slip: _matchedSlipDetail(state),
          user: widget.user,
        );
      case 'notes':
        return NotificationsView.rows(
          palette: palette,
          notifications: state.notifications,
        );
      default:
        return [];
    }
  }

  SalarySlipRecord? _matchedSlipDetail(HrState state) {
    final slip = _selectedSlip(state);
    if (slip == null) return null;
    if (state.selectedSlip?.id == slip.id) return state.selectedSlip;
    return slip;
  }

  Widget _darkMode() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Dark mode',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: ink,
            ),
          ),
          Semantics(
            label: 'Dark mode',
            toggled: dark,
            child: GestureDetector(
              onTap: () => setState(() => dark = !dark),
              child: SizedBox(
                width: 60,
                height: 44,
                child: Center(
                  child: Container(
                    width: 52,
                    height: 30,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: dark ? AppColors.orange : const Color(0xFF8892A6),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    alignment:
                        dark ? Alignment.centerRight : Alignment.centerLeft,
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
    );
  }

  String _cta(HrState state) {
    switch (scr) {
      case 'profile':
        return 'Log out';
      case 'leave':
      case 'att':
        return 'New request';
      case 'exp':
        return 'Add expense';
      case 'new-leave':
      case 'new-att':
        return 'Create request';
      case 'new-exp':
        return 'Submit expense';
      case 'sales':
        if (_salesDayComplete(state)) return '';
        if (_salesCompleted(state)) {
          return salesLogType == 'OUT'
              ? 'Check-out Completed'
              : 'Check-in Completed';
        }
        return salesLogType == 'OUT' ? 'Submit check-out' : 'Submit check-in';
      case 'pay':
        return _selectedSlip(state) == null ? '' : 'Download salary slip';
      default:
        return '';
    }
  }

  Widget _ctaBar(HrState state) {
    return Container(
      color: card,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: scr == 'sales' && _salesCompleted(state)
            ? null
            : () => _onCta(state),
        child: Container(
          width: double.infinity,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scr == 'sales' && _salesCompleted(state)
                ? const Color(0xFFD7DCE3)
                : AppColors.orange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _cta(state),
            style: TextStyle(
              color: scr == 'sales' && _salesCompleted(state)
                  ? mut
                  : AppColors.ctaInk,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onCta(HrState state) async {
    switch (scr) {
      case 'profile':
        await context.read<AuthCubit>().logout();
        break;
      case 'leave':
      case 'att':
      case 'exp':
        go('new-$scr');
        break;
      case 'new-leave':
      case 'new-att':
      case 'new-exp':
        await _submitRequest(state);
        break;
      case 'sales':
        await _submitSales(state);
        break;
      case 'pay':
        final slip = _selectedSlip(state);
        if (slip != null) {
          await context.read<HrCubit>().loadSalaryDetail(slip.id);
          if (!mounted) return;
          await context.read<HrCubit>().downloadSalary(slip.id);
        }
        break;
    }
  }

  void _resetSales() {
    salesLogType = 'IN';
    salesStamp = null;
    salesPhotoPath = null;
    salesLatitude = null;
    salesLongitude = null;
    salesLocationLabel = 'Getting location';
    salesLocating = false;
  }

  void _selectSalesLogType(String value) {
    setState(() {
      salesLogType = value;
      salesStamp = DateTime.now();
      localMsg = '';
    });
  }

  bool _salesCompleted(HrState state) {
    return _todaySalesLog(state, salesLogType) != null;
  }

  bool _salesDayComplete(HrState state) {
    return _todaySalesLog(state, 'IN') != null &&
        _todaySalesLog(state, 'OUT') != null;
  }

  CheckinRecord? _todaySalesLog(HrState state, String logType) {
    final today = HrFormat.isoDate(DateTime.now());
    CheckinRecord? match;
    for (final item in state.checkins) {
      if (item.logType != logType || !item.time.startsWith(today)) continue;
      if (match == null) {
        match = item;
        continue;
      }
      if (logType == 'IN' && item.time.compareTo(match.time) < 0) {
        match = item;
      }
      if (logType == 'OUT' && item.time.compareTo(match.time) > 0) {
        match = item;
      }
    }
    return match;
  }

  void _syncSalesMode(HrState state) {
    final today = HrFormat.isoDate(DateTime.now());
    final hasIn = state.checkins.any(
      (item) => item.logType == 'IN' && item.time.startsWith(today),
    );
    final hasOut = state.checkins.any(
      (item) => item.logType == 'OUT' && item.time.startsWith(today),
    );
    if (hasIn && !hasOut && salesLogType == 'IN' && salesStamp == null) {
      setState(() => salesLogType = 'OUT');
    }
    if (hasIn && hasOut) {
      setState(() {
        salesStamp = null;
        salesPhotoPath = null;
      });
    }
  }

  Future<void> _captureSalesPhoto() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 70,
      );
      if (file == null || !mounted) return;
      setState(() {
        salesPhotoPath = file.path;
        localMsg = '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => localMsg = 'Unable to open the camera');
    }
  }

  Future<void> _loadSalesLocation() async {
    setState(() {
      salesLocating = true;
      salesLocationLabel = 'Getting location';
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (!mounted) return;
        setState(() {
          salesLocating = false;
          salesLatitude = null;
          salesLongitude = null;
          salesLocationLabel = 'Location services are off';
        });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          salesLocating = false;
          salesLatitude = null;
          salesLongitude = null;
          salesLocationLabel = 'Location permission denied';
        });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() {
        salesLocating = false;
        salesLatitude = position.latitude;
        salesLongitude = position.longitude;
        salesLocationLabel = _coordinateLabel(
          position.latitude,
          position.longitude,
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        salesLocating = false;
        salesLatitude = null;
        salesLongitude = null;
        salesLocationLabel = 'Unable to read location';
      });
    }
  }

  String _coordinateLabel(double latitude, double longitude) {
    final ns = latitude >= 0 ? 'N' : 'S';
    final ew = longitude >= 0 ? 'E' : 'W';
    return '${latitude.abs().toStringAsFixed(4)}° $ns, ${longitude.abs().toStringAsFixed(4)}° $ew';
  }

  String _erpDateTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}:${two(value.second)}';
  }

  Future<void> _submitSales(HrState state) async {
    if (_salesCompleted(state)) return;
    if (salesStamp == null) {
      setState(() {
        localMsg = salesLogType == 'OUT'
            ? 'Tap Check-out to capture the time'
            : 'Tap Check-in to capture the time';
      });
      return;
    }
    if (salesPhotoPath == null || salesPhotoPath!.isEmpty) {
      setState(() => localMsg = 'Capture a live photo');
      return;
    }
    if (salesLatitude == null || salesLongitude == null) {
      setState(() => localMsg = 'Wait for the current location');
      return;
    }
    await context.read<HrCubit>().submitSalesCheckin(
          logType: salesLogType,
          time: _erpDateTime(salesStamp!),
          latitude: salesLatitude!,
          longitude: salesLongitude!,
          photoPath: salesPhotoPath,
        );
    if (!mounted) return;
    setState(() {
      salesStamp = null;
      salesPhotoPath = null;
      localMsg = '';
    });
    _syncSalesMode(context.read<HrCubit>().state);
  }

  Future<void> _submitRequest(HrState state) async {
    final id = scr.substring(4);
    final exp = id == 'exp';
    final leave = id == 'leave';
    final t = text.trim();
    final end = exp ? from : to;
    final selectedType = type.isEmpty
        ? (leave
            ? (state.leaveTypes.isEmpty ? '' : state.leaveTypes.first)
            : exp
                ? (state.expenseTypes.isEmpty ? '' : state.expenseTypes.first)
                : AttendanceUseCases.reasons.first)
        : type;

    if (from.isEmpty || end.isEmpty) {
      setState(() => localMsg = 'Select the date');
      return;
    }
    if (end.compareTo(from) < 0) {
      setState(() => localMsg = 'To date must be on or after from date');
      return;
    }
    if (selectedType.isEmpty) {
      setState(() => localMsg = 'Select a type');
      return;
    }
    if (t.isEmpty || (exp && !((double.tryParse(t) ?? 0) > 0))) {
      setState(() {
        localMsg = exp
            ? 'Enter a valid amount'
            : leave
                ? 'Enter a reason'
                : 'Enter an explanation';
      });
      return;
    }

    final cubit = context.read<HrCubit>();
    if (leave) {
      await cubit.createLeave(
        leaveType: selectedType,
        from: from,
        to: end,
        reason: t,
        halfDay: half,
      );
    } else if (exp) {
      await cubit.createExpense(
        expenseType: selectedType,
        date: from,
        amount: double.parse(t),
      );
    } else {
      await cubit.createAttendanceRequest(
        reason: selectedType,
        from: from,
        to: end,
        explanation: t,
      );
    }
    if (!mounted) return;
    if (cubit.state.error.isEmpty) {
      setState(() {
        final previous = stack.sublist(0, stack.length - 1);
        stack = [...previous.where((x) => x != id), id];
        localMsg = '';
        filter = 'All';
        ff = '';
        ft = '';
        listPage = 0;
      });
      _resetScroll();
    }
  }

  Widget _filterDialog() {
    Widget dateField(String label, String value, ValueChanged<String> change) {
      return HrLabeled(
        palette: palette,
        label: label,
        child: HrInputBox(
          palette: palette,
          onTap: () => pickDate(value, change),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  HrFormat.displayDate(value),
                  style: TextStyle(color: ink, fontSize: 16),
                ),
              ),
              Icon(Icons.calendar_today_outlined, size: 16, color: ink),
            ],
          ),
        ),
      );
    }

    return Positioned.fill(
      child: Container(
        color: const Color(0x8C0A0F1E),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: Semantics(
          label: scr == 'atd' ? 'Filter attendance' : 'Filter by date',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    scr == 'atd' ? 'Filter' : 'Filter by date',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  dateField('Filter from', ff, (v) => ff = v),
                  const SizedBox(height: 12),
                  dateField('Filter to', ft, (v) => ft = v),
                  if (scr == 'atd') ...[
                    const SizedBox(height: 12),
                    _attendanceStatusFilter(),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            ff = '';
                            ft = '';
                            if (scr == 'atd') filter = 'All';
                            _resetListPage();
                          }),
                          child: Container(
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text('Clear', style: TextStyle(color: ink)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            open = !open;
                            _resetListPage();
                          }),
                          child: Container(
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.orange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                color: AppColors.ctaInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HrField {
  const HrField(this.wide, this.child);
  final bool wide;
  final Widget child;
}
