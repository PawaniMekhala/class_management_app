class EnrollmentModel {
  final String id;
  final String studentId;
  final String studentNo;
  final String studentCode;
  final String studentName;
  final String? studentMobile;

  final String classId;
  final String classCode;
  final String className;
  final String subjectName;
  final String teacherName;

  final String paymentPlanId;
  final String paymentPlanName;
  final String planType;

  final String? discountId;
  final String? discountName;

  final String status;
  final String enrolledDate;
  final String origin;

  final double totalCharged;
  final double totalPaid;
  final double balance;

  final List<Map<String, dynamic>> schedules;
  final List<Map<String, dynamic>> fees;

  const EnrollmentModel({
    required this.id,
    required this.studentId,
    required this.studentNo,
    required this.studentCode,
    required this.studentName,
    this.studentMobile,
    required this.classId,
    required this.classCode,
    required this.className,
    required this.subjectName,
    required this.teacherName,
    required this.paymentPlanId,
    required this.paymentPlanName,
    required this.planType,
    this.discountId,
    this.discountName,
    required this.status,
    required this.enrolledDate,
    required this.origin,
    required this.totalCharged,
    required this.totalPaid,
    required this.balance,
    this.schedules = const [],
    this.fees = const [],
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return EnrollmentModel(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      studentMobile: json['studentMobile']?.toString(),

      classId: json['classId']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      subjectName: json['subjectName']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',

      paymentPlanId: json['paymentPlanId']?.toString() ?? '',
      paymentPlanName: json['paymentPlanName']?.toString() ?? '',
      planType: json['planType']?.toString() ?? '',

      discountId: json['discountId']?.toString(),
      discountName: json['discountName']?.toString(),

      status: json['status']?.toString() ?? '',
      enrolledDate: json['enrolledDate']?.toString() ?? '',
      origin: json['origin']?.toString() ?? '',

      totalCharged: toDouble(json['totalCharged']),
      totalPaid: toDouble(json['totalPaid']),
      balance: toDouble(json['balance']),

      schedules:
          (json['schedules'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [],

      fees:
          (json['fees'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [],
    );
  }
}
