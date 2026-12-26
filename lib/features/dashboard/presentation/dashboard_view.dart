import 'package:flutter/material.dart';

import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../hr/domain/entities/hr_models.dart';

class DashboardView {
  static List<Widget> rows({
    required HrPalette palette,
    required HolidayRecord? holiday,
    required VoidCallback onStatus,
    required VoidCallback onHoliday,
  }) {
    return [
      HrRow(
        palette: palette,
        title: 'Request status',
        detail: 'Track all your requests',
        onTap: onStatus,
      ),
      if (holiday == null)
        HrRow(
          palette: palette,
          title: 'No upcoming holiday',
          detail: 'Holiday list has no later dates',
          onTap: onHoliday,
        )
      else
        HrRow(
          palette: palette,
          title: holiday.description,
          detail: HrFormat.longDate(holiday.date),
          status: 'Holiday',
          onTap: onHoliday,
        ),
    ];
  }
}
