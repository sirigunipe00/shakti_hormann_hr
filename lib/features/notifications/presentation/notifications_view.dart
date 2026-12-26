import 'package:flutter/material.dart';

import '../../../core/theme/hr_palette.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../hr/domain/entities/hr_models.dart';

class NotificationsView {
  static List<Widget> rows({
    required HrPalette palette,
    required List<NotificationRecord> notifications,
  }) {
    if (notifications.isEmpty) {
      return [
        HrRow(
          palette: palette,
          title: 'No notifications',
          detail: 'ERPNext has no notification log entries',
        ),
      ];
    }
    return [
      for (final item in notifications)
        HrRow(
          palette: palette,
          title: item.subject,
          detail: item.detail.isEmpty ? 'Notification' : item.detail,
        ),
    ];
  }
}
