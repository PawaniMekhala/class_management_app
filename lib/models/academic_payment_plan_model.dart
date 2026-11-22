// class AcademicPaymentPlanModel {
//   final String id;
//   final String name;
//   final String planType;
//   final double fee;
//   final String? period;
//   final int? customPeriodDays;
//   final String? dueRule;
//   final int? dueDayOfMonth;
//   final DateTime? dueDate;
//   final int? numberOfSessions;
//   final int? creditExpiryDays;
//   final int? numberOfInstallments;
//   final String? freeCardEligibility;
//   final String description;
//   final double teacherSharePercent;
//   final int classCount;
//   final int enrollmentCount;

//   const AcademicPaymentPlanModel({
//     this.id = '',
//     required this.name,
//     required this.planType,
//     required this.fee,
//     this.period,
//     this.customPeriodDays,
//     this.dueRule,
//     this.dueDayOfMonth,
//     this.dueDate,
//     this.numberOfSessions,
//     this.creditExpiryDays,
//     this.numberOfInstallments,
//     this.freeCardEligibility,
//     this.description = '',
//     this.teacherSharePercent = 0,
//     this.classCount = 0,
//     this.enrollmentCount = 0,
//   });

//   factory AcademicPaymentPlanModel.fromJson(Map<String, dynamic> json) {
//     return AcademicPaymentPlanModel(
//       id: json['id']?.toString() ?? '',
//       name: json['name'] as String? ?? '',
//       planType: json['planType'] as String? ?? '',
//       fee: (json['fee'] as num?)?.toDouble() ?? 0,
//       period: json['period'] as String?,
//       customPeriodDays: (json['customPeriodDays'] as num?)?.toInt(),
//       dueRule: json['dueRule'] as String?,
//       dueDayOfMonth: (json['dueDayOfMonth'] as num?)?.toInt(),
//       dueDate: json['dueDate'] == null
//           ? null
//           : DateTime.tryParse(json['dueDate'].toString()),
//       numberOfSessions: (json['numberOfSessions'] as num?)?.toInt(),
//       creditExpiryDays: (json['creditExpiryDays'] as num?)?.toInt(),
//       numberOfInstallments: (json['numberOfInstallments'] as num?)?.toInt(),
//       freeCardEligibility: json['freeCardEligibility']?.toString(),
//       description: json['description'] as String? ?? '',
//       teacherSharePercent:
//           (json['teacherSharePercent'] as num?)?.toDouble() ?? 0,
//       classCount: (json['classCount'] as num?)?.toInt() ?? 0,
//       enrollmentCount: (json['enrollmentCount'] as num?)?.toInt() ?? 0,
//     );
//   }
// }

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

  final List<AcademicPaymentInstallmentModel> installments;
  final List<AcademicPaymentDiscountModel> discounts;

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
    this.installments = const [],
    this.discounts = const [],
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

      installments: (json['installments'] as List<dynamic>? ?? [])
          .map(
            (item) => AcademicPaymentInstallmentModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      discounts: (json['discounts'] as List<dynamic>? ?? [])
          .map(
            (item) => AcademicPaymentDiscountModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class AcademicPaymentInstallmentModel {
  final int installmentNo;
  final double amount;
  final int dueAfterDays;

  const AcademicPaymentInstallmentModel({
    required this.installmentNo,
    required this.amount,
    required this.dueAfterDays,
  });

  factory AcademicPaymentInstallmentModel.fromJson(Map<String, dynamic> json) {
    return AcademicPaymentInstallmentModel(
      installmentNo: (json['installmentNo'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dueAfterDays: (json['dueAfterDays'] as num?)?.toInt() ?? 0,
    );
  }
}

class AcademicPaymentDiscountModel {
  final String id;
  final String name;
  final String discountType;
  final double value;
  final bool isPercentage;

  const AcademicPaymentDiscountModel({
    this.id = '',
    required this.name,
    required this.discountType,
    required this.value,
    required this.isPercentage,
  });

  factory AcademicPaymentDiscountModel.fromJson(Map<String, dynamic> json) {
    return AcademicPaymentDiscountModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      discountType: json['discountType'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      isPercentage: json['isPercentage'] as bool? ?? false,
    );
  }
}
