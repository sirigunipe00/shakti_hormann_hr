import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../hr/domain/entities/hr_models.dart';

class HolidaysView {
  static const holidayColor = Color(0xFFB45309);
  static const sundayColor = AppColors.navy;

  static int visibleCount(List<HolidayRecord> holidays) => holidays.length;
}

class HolidaysCalendar extends StatefulWidget {
  const HolidaysCalendar({
    super.key,
    required this.palette,
    required this.holidays,
  });

  final HrPalette palette;
  final List<HolidayRecord> holidays;

  @override
  State<HolidaysCalendar> createState() => _HolidaysCalendarState();
}

class _HolidaysCalendarState extends State<HolidaysCalendar> {
  late DateTime _month;
  String? _selectedDate;

  @override
  void initState() {
    super.initState();
    _month = _initialMonth(widget.holidays);
  }

  @override
  void didUpdateWidget(covariant HolidaysCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holidays.isEmpty && widget.holidays.isNotEmpty) {
      _month = _initialMonth(widget.holidays);
      _selectedDate = null;
    }
  }

  DateTime _initialMonth(List<HolidayRecord> holidays) {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    if (holidays.isEmpty) return current;
    final dates = holidays
        .map((item) => DateTime.tryParse(item.date))
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (dates.isEmpty) return current;
    final first = DateTime(dates.first.year, dates.first.month);
    final last = DateTime(dates.last.year, dates.last.month);
    if (current.isBefore(first)) return first;
    if (current.isAfter(last)) return last;
    return current;
  }

  Map<String, HolidayRecord> get _byDate => {
        for (final holiday in widget.holidays) holiday.date: holiday,
      };

  List<HolidayRecord> get _monthHolidays {
    final prefix = '${_month.year}-${_month.month.toString().padLeft(2, '0')}';
    final rows = widget.holidays
        .where((item) => item.date.startsWith(prefix))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return rows;
  }

  List<HolidayRecord> get _allHolidays {
    final rows = [...widget.holidays]..sort((a, b) => a.date.compareTo(b.date));
    return rows;
  }

  Widget _holidayCard(HolidayRecord holiday) {
    final date = DateTime.tryParse(holiday.date);
    final day = date == null ? '--' : date.day.toString().padLeft(2, '0');
    final month =
        date == null ? '' : HrFormat.monthShort[date.month - 1].toUpperCase();
    final weekday = date == null ? '' : HrFormat.weekdays[date.weekday - 1];
    final selected = _selectedDate == holiday.date;
    return GestureDetector(
      onTap: () => setState(() => _selectedDate = holiday.date),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: widget.palette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    month,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    holiday.description,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: widget.palette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    weekday,
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.palette.mut,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: widget.palette.mut,
        ),
      ),
    );
  }

  List<Widget> _groupedHolidayCards(List<HolidayRecord> holidays) {
    final widgets = <Widget>[];
    String? lastKey;
    for (final holiday in holidays) {
      final date = DateTime.tryParse(holiday.date);
      final key = date == null ? holiday.date : '${date.year}-${date.month}';
      if (key != lastKey) {
        if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 8));
        final label =
            date == null ? 'Holidays' : HrFormat.months[date.month - 1];
        widgets.add(_monthHeader(label));
        lastKey = key;
      }
      widgets.add(_holidayCard(holiday));
      widgets.add(const SizedBox(height: 8));
    }
    return widgets;
  }

  DateTime? get _firstMonth {
    final dates = widget.holidays
        .map((item) => DateTime.tryParse(item.date))
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (dates.isEmpty) return null;
    return DateTime(dates.first.year, dates.first.month);
  }

  DateTime? get _lastMonth {
    final dates = widget.holidays
        .map((item) => DateTime.tryParse(item.date))
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (dates.isEmpty) return null;
    return DateTime(dates.last.year, dates.last.month);
  }

  bool get _canGoPrevious {
    final first = _firstMonth;
    return first == null || _month.isAfter(first);
  }

  bool get _canGoNext {
    final last = _lastMonth;
    return last == null || _month.isBefore(last);
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    final first = _firstMonth;
    final last = _lastMonth;
    if (first != null && next.isBefore(first)) return;
    if (last != null && next.isAfter(last)) return;
    setState(() {
      _month = next;
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    if (widget.holidays.isEmpty) {
      return HrRow(
        palette: palette,
        title: 'No holidays found',
        detail: 'This employee has no holiday list entries',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _monthButton(
                    icon: Icons.chevron_left,
                    label: 'Previous month',
                    enabled: _canGoPrevious,
                    onTap: () => _shiftMonth(-1),
                  ),
                  Expanded(
                    child: Text(
                      '${HrFormat.months[_month.month - 1]} ${_month.year}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                  ),
                  _monthButton(
                    icon: Icons.chevron_right,
                    label: 'Next month',
                    enabled: _canGoNext,
                    onTap: () => _shiftMonth(1),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final label in const [
                    'Su',
                    'Mo',
                    'Tu',
                    'We',
                    'Th',
                    'Fr',
                    'Sa',
                  ])
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.mut,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ..._dayGrid(palette),
              const SizedBox(height: 12),
              Row(
                children: [
                  _legendDot(HolidaysView.holidayColor),
                  const SizedBox(width: 6),
                  Text('Holiday',
                      style: TextStyle(fontSize: 12, color: palette.mut)),
                  const SizedBox(width: 14),
                  _legendDot(HolidaysView.sundayColor),
                  const SizedBox(width: 6),
                  Text('Sunday',
                      style: TextStyle(fontSize: 12, color: palette.mut)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _monthHeader('${HrFormat.months[_month.month - 1]} holidays'),
        if (_monthHolidays.isEmpty)
          HrRow(
            palette: palette,
            title: 'No holidays this month',
            detail: 'Use the arrows to open another month',
          )
        else
          for (final holiday in _monthHolidays) ...[
            _holidayCard(holiday),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 38),
        // _monthHeader('All holidays'),
        // Divider(color: AppColors.orange, thickness: 2,),
        ..._groupedHolidayCards(_allHolidays),
      ],
    );
  }

  List<Widget> _dayGrid(HrPalette palette) {
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = <Widget>[
      for (var i = 0; i < firstWeekday; i++) const SizedBox.shrink(),
      for (var day = 1; day <= daysInMonth; day++) _dayCell(palette, day),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 4));
      rows.add(
        Row(
          children: [
            for (var c = 0; c < 7; c++) Expanded(child: cells[i + c]),
          ],
        ),
      );
    }
    return rows;
  }

  Widget _dayCell(HrPalette palette, int day) {
    final date = DateTime(_month.year, _month.month, day);
    final iso = HrFormat.isoDate(date);
    final holiday = _byDate[iso];
    final today = DateTime.now();
    final isToday = today.year == date.year &&
        today.month == date.month &&
        today.day == date.day;
    final selected = _selectedDate == iso;
    Color? fill;
    Color text = palette.ink;
    if (holiday != null) {
      fill = holiday.weeklyOff
          ? HolidaysView.sundayColor
          : HolidaysView.holidayColor;
      text = Colors.white;
    }
    return Padding(
      padding: const EdgeInsets.all(2),
      child: GestureDetector(
        onTap:
            holiday == null ? null : () => setState(() => _selectedDate = iso),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  selected || isToday ? AppColors.orange : Colors.transparent,
            ),
          ),
          child: Text(
            '$day',
            style: TextStyle(
              fontSize: 13,
              fontWeight: holiday != null || isToday
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: text,
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthButton({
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
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: enabled ? widget.palette.pri : AppColors.border,
          ),
        ),
      ),
    );
  }

  Widget _legendDot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
