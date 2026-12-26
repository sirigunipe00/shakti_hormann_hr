class HrPaging {
  static const pageSize = 50;

  static List<T> pageItems<T>(List<T> items, int page) {
    if (items.isEmpty) return items;
    final start = clampPage(page, items.length) * pageSize;
    final end =
        start + pageSize > items.length ? items.length : start + pageSize;
    return items.sublist(start, end);
  }

  static int clampPage(int page, int total) {
    if (total <= 0 || page <= 0) return 0;
    final last = (total - 1) ~/ pageSize;
    return page > last ? last : page;
  }

  static int shownCount(int total, int page) {
    if (total <= 0) return 0;
    final start = clampPage(page, total) * pageSize;
    final remaining = total - start;
    return remaining > pageSize ? pageSize : remaining;
  }

  static String rangeLabel(int total, int page) {
    if (total <= 0) return '0 of 0';
    final current = clampPage(page, total);
    final start = current * pageSize + 1;
    final end = start + shownCount(total, current) - 1;
    return '${formatCount(start)}-${formatCount(end)} of ${formatCount(total)}';
  }

  static String formatCount(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static bool hasPrevious(int page) => page > 0;

  static bool hasNext(int total, int page) =>
      (clampPage(page, total) + 1) * pageSize < total;
}
