class TuteDistributionModel {
  final String id;
  final String materialId;
  final String materialTitle;
  final String unitNo;

  final String studentId;
  final String studentNo;
  final String studentName;

  final String className;
  final String subjectName;
  final String distributionType;

  final DateTime? distributedDate;
  final DateTime? distributedTime;
  final String distributedBy;

  final bool isReissue;
  final String? reissueReason;
  final String? reissueStatus;
  final String? approvedBy;

  const TuteDistributionModel({
    required this.id,
    required this.materialId,
    required this.materialTitle,
    required this.unitNo,
    required this.studentId,
    required this.studentNo,
    required this.studentName,
    required this.className,
    required this.subjectName,
    required this.distributionType,
    this.distributedDate,
    this.distributedTime,
    required this.distributedBy,
    this.isReissue = false,
    this.reissueReason,
    this.reissueStatus,
    this.approvedBy,
  });

  factory TuteDistributionModel.fromJson(Map<String, dynamic> json) {
    return TuteDistributionModel(
      id: json['id']?.toString() ?? '',
      materialId: json['materialId']?.toString() ?? '',
      materialTitle: json['materialTitle']?.toString() ?? '',
      unitNo: json['unitNo']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      subjectName: json['subjectName']?.toString() ?? '',
      distributionType: json['distributionType']?.toString() ?? '',
      distributedDate: _parseDate(json['distributedDate']),
      distributedTime: _parseDate(json['distributedTime']),
      distributedBy: json['distributedBy']?.toString() ?? '',
      isReissue: json['isReissue'] == true,
      reissueReason: json['reissueReason']?.toString(),
      reissueStatus: json['reissueStatus']?.toString(),
      approvedBy: json['approvedBy']?.toString(),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    // Handles ISO dates and timestamps.
    final isoDate = DateTime.tryParse(text);
    if (isoDate != null) return isoDate;

    // Handles API dates such as "28 Nov 2026".
    final parts = text.split(' ');
    if (parts.length != 3) return null;

    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    try {
      final day = int.parse(parts[0]);
      final month = months[parts[1]];
      final year = int.parse(parts[2]);

      if (month == null) return null;

      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }
}
