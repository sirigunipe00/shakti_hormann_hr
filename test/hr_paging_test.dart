import 'package:flutter_test/flutter_test.dart';
import 'package:shakti_hormann_hr/core/utils/hr_paging.dart';

void main() {
  test('shows the first mail-style range on page one', () {
    final items = List<int>.generate(87, (index) => index);
    expect(
        HrPaging.pageItems(items, 0), List<int>.generate(50, (index) => index));
    expect(HrPaging.shownCount(87, 0), 50);
    expect(HrPaging.rangeLabel(87, 0), '1-50 of 87');
    expect(HrPaging.hasPrevious(0), isFalse);
    expect(HrPaging.hasNext(87, 0), isTrue);
  });

  test('shows the remaining mail-style range on the next page', () {
    final items = List<int>.generate(87, (index) => index);
    expect(
      HrPaging.pageItems(items, 1),
      List<int>.generate(37, (index) => index + 50),
    );
    expect(HrPaging.shownCount(87, 1), 37);
    expect(HrPaging.rangeLabel(87, 1), '51-87 of 87');
    expect(HrPaging.hasPrevious(1), isTrue);
    expect(HrPaging.hasNext(87, 1), isFalse);
  });

  test('formats thousands like mail', () {
    expect(HrPaging.rangeLabel(3993, 1), '51-100 of 3,993');
  });
}
