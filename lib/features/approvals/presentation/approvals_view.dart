import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';
import '../domain/approval_usecases.dart';

class ApprovalsView {
  static int visibleCount(List<RequestRecord> records, String tab) =>
      records.where((record) => record.category == tab).length;

  static List<Widget> rows({
    required HrPalette palette,
    required List<RequestRecord> records,
    required String tab,
    required SessionUser user,
    required ValueChanged<RequestRecord> onOpen,
    required void Function(RequestRecord request, bool approve) onDecide,
  }) {
    final list = records.where((record) => record.category == tab).toList();
    if (list.isEmpty) {
      return [
        HrRow(
          palette: palette,
          title: 'No pending requests',
          detail: '$tab requests are all reviewed',
        ),
      ];
    }
    return [
      for (final request in list)
        _ApprovalCard(
          palette: palette,
          request: request,
          canDecide: ApprovalUseCases.canDecide(user, request),
          onOpen: () => onOpen(request),
          onDecide: (approve) => onDecide(request, approve),
        ),
    ];
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.palette,
    required this.request,
    required this.canDecide,
    required this.onOpen,
    required this.onDecide,
  });

  final HrPalette palette;
  final RequestRecord request;
  final bool canDecide;
  final VoidCallback onOpen;
  final ValueChanged<bool> onDecide;

  @override
  Widget build(BuildContext context) {
    final who = request.employeeName.isEmpty
        ? request.detail
        : request.employeeName;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        '${HrFormat.span(request.from, request.to)}, $who',
                        style: TextStyle(fontSize: 12, color: palette.mut),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  request.status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HrRow.statusColors[request.status] ?? AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          if (canDecide) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    label: 'Reject',
                    color: const Color(0xFFF8E8E7),
                    textColor: const Color(0xFFB3261E),
                    onTap: () => onDecide(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    label: 'Approve',
                    color: AppColors.orange,
                    textColor: AppColors.ctaInk,
                    onTap: () => onDecide(true),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
