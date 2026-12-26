import 'package:equatable/equatable.dart';

class SessionUser extends Equatable {
  const SessionUser({
    required this.userId,
    required this.userName,
    required this.email,
    required this.employeeId,
    required this.employeeName,
    required this.firstName,
    required this.designation,
    required this.department,
    required this.company,
    required this.dateOfJoining,
    required this.holidayList,
    required this.defaultShift,
    required this.leaveApprover,
    required this.expenseApprover,
  });

  final String userId;
  final String userName;
  final String email;
  final String employeeId;
  final String employeeName;
  final String firstName;
  final String designation;
  final String department;
  final String company;
  final String dateOfJoining;
  final String holidayList;
  final String defaultShift;
  final String leaveApprover;
  final String expenseApprover;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'email': email,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'firstName': firstName,
        'designation': designation,
        'department': department,
        'company': company,
        'dateOfJoining': dateOfJoining,
        'holidayList': holidayList,
        'defaultShift': defaultShift,
        'leaveApprover': leaveApprover,
        'expenseApprover': expenseApprover,
      };

  factory SessionUser.fromJson(Map<String, dynamic> json) {
    return SessionUser(
      userId: '${json['userId'] ?? ''}',
      userName: '${json['userName'] ?? ''}',
      email: '${json['email'] ?? ''}',
      employeeId: '${json['employeeId'] ?? ''}',
      employeeName: '${json['employeeName'] ?? ''}',
      firstName: '${json['firstName'] ?? ''}',
      designation: '${json['designation'] ?? ''}',
      department: '${json['department'] ?? ''}',
      company: '${json['company'] ?? ''}',
      dateOfJoining: '${json['dateOfJoining'] ?? ''}',
      holidayList: '${json['holidayList'] ?? ''}',
      defaultShift: '${json['defaultShift'] ?? ''}',
      leaveApprover: '${json['leaveApprover'] ?? ''}',
      expenseApprover: '${json['expenseApprover'] ?? ''}',
    );
  }

  @override
  List<Object?> get props => [
        userId,
        userName,
        email,
        employeeId,
        employeeName,
        firstName,
        designation,
        department,
        company,
        dateOfJoining,
        holidayList,
        defaultShift,
        leaveApprover,
        expenseApprover,
      ];
}
