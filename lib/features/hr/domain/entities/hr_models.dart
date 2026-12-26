class RequestRecord {
  const RequestRecord({
    required this.id,
    required this.category,
    required this.title,
    required this.detail,
    required this.status,
    required this.from,
    required this.to,
    required this.approver,
    required this.docstatus,
    this.employeeId = '',
    this.employeeName = '',
  });

  final String id;
  final String category;
  final String title;
  final String detail;
  final String status;
  final String from;
  final String to;
  final String approver;
  final int docstatus;
  final String employeeId;
  final String employeeName;
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.employeeName,
    required this.date,
    required this.status,
    required this.company,
    required this.department,
    required this.lateEntry,
    required this.earlyExit,
    required this.leaveType,
  });

  final String id;
  final String employeeName;
  final String date;
  final String status;
  final String company;
  final String department;
  final bool lateEntry;
  final bool earlyExit;
  final String leaveType;
}

class CheckinRecord {
  const CheckinRecord({
    required this.id,
    required this.time,
    required this.logType,
    this.latitude = 0,
    this.longitude = 0,
  });

  final String id;
  final String time;
  final String logType;
  final double latitude;
  final double longitude;
}

class HolidayRecord {
  const HolidayRecord({
    required this.date,
    required this.description,
    required this.weeklyOff,
  });

  final String date;
  final String description;
  final bool weeklyOff;
}

class SalarySlipRecord {
  const SalarySlipRecord({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.netPay,
    required this.earnings,
    required this.deductions,
    this.employeeId = '',
    this.employeeName = '',
    this.designation = '',
    this.company = '',
    this.salaryStructure = '',
    this.payrollFrequency = '',
    this.postingDate = '',
    this.status = '',
    this.totalWorkingDays = 0,
    this.paymentDays = 0,
    this.absentDays = 0,
    this.grossPay = 0,
    this.totalDeduction = 0,
    this.totalInWords = '',
  });

  final String id;
  final String startDate;
  final String endDate;
  final double netPay;
  final List<SalaryLine> earnings;
  final List<SalaryLine> deductions;
  final String employeeId;
  final String employeeName;
  final String designation;
  final String company;
  final String salaryStructure;
  final String payrollFrequency;
  final String postingDate;
  final String status;
  final double totalWorkingDays;
  final double paymentDays;
  final double absentDays;
  final double grossPay;
  final double totalDeduction;
  final String totalInWords;
}

class SalaryLine {
  const SalaryLine({
    required this.label,
    required this.amount,
    this.yearToDate = 0,
  });

  final String label;
  final double amount;
  final double yearToDate;
}

class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.subject,
    required this.detail,
  });

  final String id;
  final String subject;
  final String detail;
}

class LeaveBalance {
  const LeaveBalance({
    required this.remaining,
    required this.pending,
  });

  final double remaining;
  final double pending;
}
