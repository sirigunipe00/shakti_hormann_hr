import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../../core/widgets/hr_widgets.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

class SalaryView {
  static List<Widget> rows({
    required HrPalette palette,
    required SalarySlipRecord? slip,
    required SessionUser user,
  }) {
    if (slip == null) {
      return [
        HrRow(
          palette: palette,
          title: 'No salary slip',
          detail: 'No submitted slip for this month',
        ),
      ];
    }
    return [
      SalarySlipDetail(palette: palette, slip: slip, user: user),
    ];
  }
}

class SalarySlipDetail extends StatelessWidget {
  const SalarySlipDetail({
    super.key,
    required this.palette,
    required this.slip,
    required this.user,
  });

  final HrPalette palette;
  final SalarySlipRecord slip;
  final SessionUser user;

  @override
  Widget build(BuildContext context) {
    final name = slip.employeeName.isEmpty ? user.employeeName : slip.employeeName;
    final designation =
        slip.designation.isEmpty ? user.designation : slip.designation;
    final employeeId = slip.employeeId.isEmpty ? user.employeeId : slip.employeeId;
    final company = slip.company.isEmpty ? user.company : slip.company;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.navy.withOpacity(0.10),
                    child: Text(
                      name.isEmpty ? '?' : name[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: palette.ink,
                          ),
                        ),
                        if (designation.isNotEmpty)
                          Text(
                            designation,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: palette.mut,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (slip.status.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        slip.status,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _info('Employee ID', employeeId)),
                  const SizedBox(width: 12),
                  Expanded(child: _info('Company', company)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _info(
                      'Period',
                      '${_periodDate(slip.startDate)} – ${_periodDate(slip.endDate)}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _info('Posting Date', _periodDate(slip.postingDate)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _info('Payroll Freq.', slip.payrollFrequency),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _info('Salary Structure', slip.salaryStructure),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Attendance'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _dayTile(
                      HrFormat.days(slip.totalWorkingDays),
                      'Working Days',
                      AppColors.navy,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _dayTile(
                      HrFormat.days(slip.paymentDays),
                      'Payment Days',
                      AppColors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _dayTile(
                      HrFormat.days(slip.absentDays),
                      'Absent Days',
                      const Color(0xFFE5484D),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _linesCard('Earnings', slip.earnings, empty: 'No earnings'),
        const SizedBox(height: 12),
        _linesCard('Deductions', slip.deductions, empty: 'No deductions'),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Summary'),
              const SizedBox(height: 12),
              _amountRow('Gross Pay', slip.grossPay, palette.ink),
              const SizedBox(height: 10),
              _amountRow(
                'Total Deduction',
                slip.totalDeduction,
                const Color(0xFFE5484D),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppColors.border),
              ),
              _amountRow('Net Pay', slip.netPay, AppColors.navy, strong: true),
              if (slip.totalInWords.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    slip.totalInWords,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: palette.ink,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: palette.ink,
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: palette.mut,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isEmpty ? '—' : value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: palette.ink,
          ),
        ),
      ],
    );
  }

  Widget _dayTile(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _linesCard(
    String title,
    List<SalaryLine> lines, {
    required String empty,
  }) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(title),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  'Component',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.mut,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Amount',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.mut,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'YTD',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.mut,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (lines.isEmpty)
            Text(
              empty,
              style: TextStyle(fontSize: 13, color: palette.mut),
            )
          else
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      lines[i].label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: palette.ink,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      HrFormat.salaryMoney(lines[i].amount),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.ink,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      HrFormat.salaryMoney(lines[i].yearToDate),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Widget _amountRow(
    String label,
    double amount,
    Color color, {
    bool strong = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
              color: palette.ink,
            ),
          ),
        ),
        Text(
          HrFormat.salaryMoney(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  String _periodDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    return '${date.day.toString().padLeft(2, '0')} ${HrFormat.monthShort[date.month - 1]} ${date.year}';
  }
}
