class PaymentCharge {
  final int id;
  final int instituteId;
  final int studentId;
  final int enrollmentId;
  final int classId;
  final String className;
  final String description;
  final DateTime dueDate;
  final double originalAmount;
  final double discountAmount;
  final double paidAmount;
  final String? discountDescription;
  final String? tuteDescription;

  const PaymentCharge({
    required this.id,
    required this.instituteId,
    required this.studentId,
    required this.enrollmentId,
    required this.classId,
    required this.className,
    required this.description,
    required this.dueDate,
    required this.originalAmount,
    this.discountAmount = 0,
    this.paidAmount = 0,
    this.discountDescription,
    this.tuteDescription,
  });

  double get netAmount =>
      (originalAmount - discountAmount).clamp(0.0, double.infinity).toDouble();

  double get balance =>
      (netAmount - paidAmount).clamp(0.0, double.infinity).toDouble();

  bool get isPaid => balance <= 0.001;

  bool get isOverdue =>
      !isPaid &&
      DateTime(dueDate.year, dueDate.month, dueDate.day).isBefore(
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
      );

  PaymentCharge copyWith({double? paidAmount}) {
    return PaymentCharge(
      id: id,
      instituteId: instituteId,
      studentId: studentId,
      enrollmentId: enrollmentId,
      classId: classId,
      className: className,
      description: description,
      dueDate: dueDate,
      originalAmount: originalAmount,
      discountAmount: discountAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      discountDescription: discountDescription,
      tuteDescription: tuteDescription,
    );
  }
}

class PaymentAllocation {
  final int chargeId;
  final double amount;

  const PaymentAllocation({required this.chargeId, required this.amount});
}

class StudentPayment {
  final int id;
  final int instituteId;
  final int studentId;
  final DateTime paidAt;
  final String method;
  final double amount;
  final List<PaymentAllocation> allocations;
  final String receiptNumber;
  final String? referenceNumber;

  const StudentPayment({
    required this.id,
    required this.instituteId,
    required this.studentId,
    required this.paidAt,
    required this.method,
    required this.amount,
    required this.allocations,
    required this.receiptNumber,
    this.referenceNumber,
  });
}

class PaymentStudent {
  final String studentId;
  final String studentNo;
  final String studentCode;
  final String fullName;
  final String mobile;
  final String status;
  final double balance;
  final String? gradeName;

  const PaymentStudent({
    required this.studentId,
    required this.studentNo,
    required this.studentCode,
    required this.fullName,
    required this.mobile,
    required this.status,
    required this.balance,
    this.gradeName,
  });

  factory PaymentStudent.fromJson(Map<String, dynamic> json) {
    return PaymentStudent(
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      gradeName: json['gradeName']?.toString(),
    );
  }
}

class PaymentStudentAccount {
  final String studentId;
  final String studentNo;
  final String studentCode;
  final String fullName;
  final String mobile;
  final String status;
  final double totalDue;
  final double overdueAmount;
  final List<PaymentEnrollmentAccount> enrollments;
  final List<PaymentOpenFee> openFees;

  const PaymentStudentAccount({
    required this.studentId,
    required this.studentNo,
    required this.studentCode,
    required this.fullName,
    required this.mobile,
    required this.status,
    required this.totalDue,
    required this.overdueAmount,
    required this.enrollments,
    required this.openFees,
  });

  factory PaymentStudentAccount.fromJson(Map<String, dynamic> json) {
    return PaymentStudentAccount(
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      totalDue: (json['totalDue'] as num?)?.toDouble() ?? 0,
      overdueAmount: (json['overdueAmount'] as num?)?.toDouble() ?? 0,
      enrollments: (json['enrollments'] as List? ?? [])
          .map(
            (item) => PaymentEnrollmentAccount.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      openFees: (json['openFees'] as List? ?? [])
          .map(
            (item) => PaymentOpenFee.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class PaymentEnrollmentAccount {
  final String enrollmentId;
  final String classCode;
  final String className;
  final String planName;
  final String planType;
  final String status;
  final String? currentPeriod;
  final String? currentPeriodStatus;
  final String? nextPeriod;
  final double? nextPeriodAmount;
  final double balance;
  final double charged;
  final double paid;
  // final int pendingTutes;
  final List<dynamic> pendingTutes;

  const PaymentEnrollmentAccount({
    required this.enrollmentId,
    required this.classCode,
    required this.className,
    required this.planName,
    required this.planType,
    required this.status,
    this.currentPeriod,
    this.currentPeriodStatus,
    this.nextPeriod,
    this.nextPeriodAmount,
    required this.balance,
    required this.charged,
    required this.paid,
    required this.pendingTutes,
  });

  factory PaymentEnrollmentAccount.fromJson(Map<String, dynamic> json) {
    return PaymentEnrollmentAccount(
      enrollmentId: json['enrollmentId']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      planName: json['planName']?.toString() ?? '',
      planType: json['planType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      currentPeriod: json['currentPeriod']?.toString(),
      currentPeriodStatus: json['currentPeriodStatus']?.toString(),
      nextPeriod: json['nextPeriod']?.toString(),
      nextPeriodAmount: (json['nextPeriodAmount'] as num?)?.toDouble(),
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      charged: (json['charged'] as num?)?.toDouble() ?? 0,
      paid: (json['paid'] as num?)?.toDouble() ?? 0,
      // pendingTutes: (json['pendingTutes'] as num?)?.toInt() ?? 0,
      pendingTutes: (json['pendingTutes'] as List?) ?? [],
    );
  }
}

class PaymentOpenFee {
  final String id;
  final String? enrollmentId;
  final String feeType;
  final String description;
  final String? className;
  final int sessionsUsed;
  final double amount;
  final double discountAmount;
  final double netAmount;
  final double paidAmount;
  final String dueDate;
  final String status;
  final bool isOverdue;
  final String? periodStart;
  final String? periodEnd;

  const PaymentOpenFee({
    required this.id,
    this.enrollmentId,
    required this.feeType,
    required this.description,
    this.className,
    required this.sessionsUsed,
    required this.amount,
    required this.discountAmount,
    required this.netAmount,
    required this.paidAmount,
    required this.dueDate,
    required this.status,
    required this.isOverdue,
    this.periodStart,
    this.periodEnd,
  });

  double get balance =>
      (netAmount - paidAmount).clamp(0.0, double.infinity).toDouble();

  factory PaymentOpenFee.fromJson(Map<String, dynamic> json) {
    return PaymentOpenFee(
      id: json['id']?.toString() ?? '',
      enrollmentId: json['enrollmentId']?.toString(),
      feeType: json['feeType']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      className: json['className']?.toString(),
      sessionsUsed: (json['sessionsUsed'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      dueDate: json['dueDate']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      isOverdue: json['isOverdue'] == true,
      periodStart: json['periodStart']?.toString(),
      periodEnd: json['periodEnd']?.toString(),
    );
  }
}
