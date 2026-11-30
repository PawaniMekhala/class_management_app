class RefundModel {
  final String id;
  final String refundNo;
  final String paymentId;
  final String receiptNo;
  final String? reference;

  final String studentName;
  final String studentNo;
  final String studentCode;

  final String refundType;
  final double amount;
  final String reason;
  final String status;

  final String requestedByName;
  final String? approvedByName;

  final DateTime requestedDate;
  final DateTime? approvedDate;
  final DateTime? processedDate;

  const RefundModel({
    required this.id,
    required this.refundNo,
    required this.paymentId,
    required this.receiptNo,
    this.reference,
    required this.studentName,
    required this.studentNo,
    required this.studentCode,
    required this.refundType,
    required this.amount,
    required this.reason,
    required this.status,
    required this.requestedByName,
    this.approvedByName,
    required this.requestedDate,
    this.approvedDate,
    this.processedDate,
  });

  factory RefundModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime(2000);

      if (value is DateTime) return value;

      final text = value.toString().trim();

      try {
        return DateTime.parse(text);
      } catch (_) {
        final parts = text.split(' ');
        if (parts.length == 3) {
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

          final month = months[parts[1]];
          if (month != null) {
            return DateTime(int.parse(parts[2]), month, int.parse(parts[0]));
          }
        }

        throw FormatException('Invalid refund date: $text');
      }
    }

    return RefundModel(
      id: json['id']?.toString() ?? '',
      refundNo: json['refundNo']?.toString() ?? '',
      paymentId: json['paymentId']?.toString() ?? '',
      receiptNo: json['receiptNo']?.toString() ?? '',
      reference: json['reference']?.toString(),
      studentName: json['studentName']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      refundType: json['refundType']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      requestedByName: json['requestedByName']?.toString() ?? '',
      approvedByName: json['approvedByName']?.toString(),
      requestedDate: parseDate(json['requestedDate']),
      approvedDate: json['approvedDate'] == null
          ? null
          : parseDate(json['approvedDate']),
      processedDate: json['processedDate'] == null
          ? null
          : parseDate(json['processedDate']),
    );
  }

  // Compatibility getters for the existing Refunds tab.
  String get refundNumber => refundNo;
  String get receiptNumber => receiptNo;
  String get studentCodeDisplay => studentCode;
  String? get referenceNumber => reference;
  DateTime get requestedAt => requestedDate;
  DateTime? get processedAt => processedDate;
  String? get processedBy => approvedByName;
}
