class InstituteRulesModel {
  final double registrationFee;
  final int lateGraceMinutes;
  final int checkInWindowMinutes;
  final int maxUnpaidEntries;
  final int paymentReminderDaysBefore;
  final bool notifyParentOnCheckIn;
  final bool requireConsentToLinkStudent;
  final double expenseApprovalLimit;
  final double advanceApprovalLimit;

  const InstituteRulesModel({
    required this.registrationFee,
    required this.lateGraceMinutes,
    required this.checkInWindowMinutes,
    required this.maxUnpaidEntries,
    required this.paymentReminderDaysBefore,
    required this.notifyParentOnCheckIn,
    required this.requireConsentToLinkStudent,
    required this.expenseApprovalLimit,
    required this.advanceApprovalLimit,
  });

  factory InstituteRulesModel.fromJson(Map<String, dynamic> json) {
    return InstituteRulesModel(
      registrationFee: (json['registrationFee'] as num?)?.toDouble() ?? 0,
      lateGraceMinutes: (json['lateGraceMinutes'] as num?)?.toInt() ?? 0,
      checkInWindowMinutes:
          (json['checkInWindowMinutes'] as num?)?.toInt() ?? 0,
      maxUnpaidEntries: (json['maxUnpaidEntries'] as num?)?.toInt() ?? 0,
      paymentReminderDaysBefore:
          (json['paymentReminderDaysBefore'] as num?)?.toInt() ?? 0,
      notifyParentOnCheckIn: json['notifyParentOnCheckIn'] == true,
      requireConsentToLinkStudent: json['requireConsentToLinkStudent'] == true,
      expenseApprovalLimit:
          (json['expenseApprovalLimit'] as num?)?.toDouble() ?? 0,
      advanceApprovalLimit:
          (json['advanceApprovalLimit'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registrationFee': registrationFee,
      'lateGraceMinutes': lateGraceMinutes,
      'checkInWindowMinutes': checkInWindowMinutes,
      'maxUnpaidEntries': maxUnpaidEntries,
      'paymentReminderDaysBefore': paymentReminderDaysBefore,
      'notifyParentOnCheckIn': notifyParentOnCheckIn,
      'requireConsentToLinkStudent': requireConsentToLinkStudent,
      'expenseApprovalLimit': expenseApprovalLimit,
      'advanceApprovalLimit': advanceApprovalLimit,
    };
  }

  InstituteRulesModel copyWith({
    double? registrationFee,
    int? lateGraceMinutes,
    int? checkInWindowMinutes,
    int? maxUnpaidEntries,
    int? paymentReminderDaysBefore,
    bool? notifyParentOnCheckIn,
    bool? requireConsentToLinkStudent,
    double? expenseApprovalLimit,
    double? advanceApprovalLimit,
  }) {
    return InstituteRulesModel(
      registrationFee: registrationFee ?? this.registrationFee,
      lateGraceMinutes: lateGraceMinutes ?? this.lateGraceMinutes,
      checkInWindowMinutes: checkInWindowMinutes ?? this.checkInWindowMinutes,
      maxUnpaidEntries: maxUnpaidEntries ?? this.maxUnpaidEntries,
      paymentReminderDaysBefore:
          paymentReminderDaysBefore ?? this.paymentReminderDaysBefore,
      notifyParentOnCheckIn:
          notifyParentOnCheckIn ?? this.notifyParentOnCheckIn,
      requireConsentToLinkStudent:
          requireConsentToLinkStudent ?? this.requireConsentToLinkStudent,
      expenseApprovalLimit: expenseApprovalLimit ?? this.expenseApprovalLimit,
      advanceApprovalLimit: advanceApprovalLimit ?? this.advanceApprovalLimit,
    );
  }
}
