class AcademicPaymentPlanModel {
  final String id;
  final String name;
  final String planType;
  final double fee;
  final String? period;
  final int? customPeriodDays;
  final String? dueRule;
  final int? dueDayOfMonth;
  final DateTime? dueDate;
  final int? numberOfSessions;
  final int? creditExpiryDays;
  final int? numberOfInstallments;
  final String? freeCardEligibility;
  final String description;
  final double teacherSharePercent;
  final int classCount;
  final int enrollmentCount;

  const AcademicPaymentPlanModel({
    this.id = '',
    required this.name,
    required this.planType,
    required this.fee,
    this.period,
    this.customPeriodDays,
    this.dueRule,
    this.dueDayOfMonth,
    this.dueDate,
    this.numberOfSessions,
    this.creditExpiryDays,
    this.numberOfInstallments,
    this.freeCardEligibility,
    this.description = '',
    this.teacherSharePercent = 0,
    this.classCount = 0,
    this.enrollmentCount = 0,
  });

  factory AcademicPaymentPlanModel.fromJson(Map<String, dynamic> json) {
    return AcademicPaymentPlanModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      planType: json['planType'] as String? ?? '',
      fee: (json['fee'] as num?)?.toDouble() ?? 0,
      period: json['period'] as String?,
      customPeriodDays: (json['customPeriodDays'] as num?)?.toInt(),
      dueRule: json['dueRule'] as String?,
      dueDayOfMonth: (json['dueDayOfMonth'] as num?)?.toInt(),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.tryParse(json['dueDate'].toString()),
      numberOfSessions: (json['numberOfSessions'] as num?)?.toInt(),
      creditExpiryDays: (json['creditExpiryDays'] as num?)?.toInt(),
      numberOfInstallments: (json['numberOfInstallments'] as num?)?.toInt(),
      freeCardEligibility: json['freeCardEligibility']?.toString(),
      description: json['description'] as String? ?? '',
      teacherSharePercent:
          (json['teacherSharePercent'] as num?)?.toDouble() ?? 0,
      classCount: (json['classCount'] as num?)?.toInt() ?? 0,
      enrollmentCount: (json['enrollmentCount'] as num?)?.toInt() ?? 0,
    );
  }
}
