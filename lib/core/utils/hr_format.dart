class HrFormat {
  static const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const monthShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String displayDate(String iso) {
    if (iso.isEmpty) return 'dd/mm/yyyy';
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  static String shortDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    return '${date.day} ${monthShort[date.month - 1]}';
  }

  static String longDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    final weekday = weekdays[date.weekday - 1].substring(0, 3);
    return '$weekday, ${date.day} ${monthShort[date.month - 1]} ${date.year}';
  }

  static String span(String from, String to) {
    if (from.isEmpty) return '';
    if (to.isEmpty || to == from) return shortDate(from);
    return '${shortDate(from)} to ${shortDate(to)}';
  }

  static String timeLabel(String? value) {
    if (value == null || value.isEmpty) return '--:--';
    final parsed = DateTime.tryParse(value.replaceFirst(' ', 'T'));
    if (parsed == null) return value;
    final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final suffix = parsed.hour >= 12 ? 'pm' : 'am';
    return '${hour.toString().padLeft(2, '0')}:$minute $suffix';
  }

  static String money(num value) {
    final negative = value < 0;
    final absolute = value.abs();
    final whole = absolute.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      buffer.write(whole[i]);
      if (remaining > 1 && remaining % 3 == 1 && remaining != 1) {
        // Indian grouping is handled below.
      }
    }
    final grouped = _indian(whole);
    return '${negative ? '−' : ''}₹$grouped';
  }

  static String salaryMoney(num value) {
    final negative = value < 0;
    final paiseTotal = (value.abs() * 100).round();
    final whole = (paiseTotal ~/ 100).toString();
    final paise = (paiseTotal % 100).toString().padLeft(2, '0');
    return '${negative ? '−' : ''}₹${_indian(whole)}.$paise';
  }

  static String days(num value) {
    if (value == value.roundToDouble()) return '${value.round()}';
    return value.toStringAsFixed(1);
  }

  static String _indian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$lastThree';
  }

  static String greetingDate(DateTime now) {
    return '${weekdays[now.weekday - 1]}, ${now.day} ${monthShort[now.month - 1]}';
  }
}
