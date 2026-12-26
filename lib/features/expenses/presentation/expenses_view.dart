import 'package:flutter/material.dart';

import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../hr/domain/entities/hr_models.dart';

class ExpensesView {
  static List<Widget> rows({
    required HrPalette palette,
    required List<RequestRecord> records,
    required ValueChanged<RequestRecord> onOpen,
  }) {
    if (records.isEmpty) {
      return [
        HrRow(
          palette: palette,
          title: 'No requests found',
          detail: 'Change the dates or status',
        ),
      ];
    }
    return [
      for (final request in records)
        HrRow(
          palette: palette,
          title: request.title,
          detail:
              '${HrFormat.span(request.from, request.to)}, ${request.detail}',
          status: request.status,
          onTap: () => onOpen(request),
        ),
    ];
  }
}
