class ExpenseModel {
  final String id;
  final String voucherNo;
  final String expenseCategoryId;
  final String categoryName;
  final double amount;
  final String description;
  final String expenseDate;
  final String method;
  final String? reference;
  final bool hasBill;
  final String status;
  final String createdDate;
  final String? requestedByName;
  final String? approvedByName;
  final String? instituteName;
  final String? instituteAddress;
  final String? instituteContact;
  final String? recordedByName;
  final String? recordedTime;

  const ExpenseModel({
    required this.id,
    required this.voucherNo,
    required this.expenseCategoryId,
    required this.categoryName,
    required this.amount,
    required this.description,
    required this.expenseDate,
    required this.method,
    this.reference,
    required this.hasBill,
    required this.status,
    required this.createdDate,
    this.requestedByName,
    this.approvedByName,
    this.instituteName,
    this.instituteAddress,
    this.instituteContact,
    this.recordedByName,
    this.recordedTime,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id']?.toString() ?? '',
      voucherNo: json['voucherNo']?.toString() ?? '',
      expenseCategoryId: json['expenseCategoryId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString() ?? '',
      expenseDate: json['expenseDate']?.toString() ?? '',
      method: json['method']?.toString() ?? '',
      reference: json['reference']?.toString(),
      hasBill: json['hasBill'] == true,
      status: json['status']?.toString() ?? '',
      createdDate: json['createdDate']?.toString() ?? '',
      requestedByName: json['requestedByName']?.toString(),
      approvedByName: json['approvedByName']?.toString(),
      instituteName: json['instituteName']?.toString(),
      instituteAddress: json['instituteAddress']?.toString(),
      instituteContact: json['instituteContact']?.toString(),
      recordedByName: json['recordedByName']?.toString(),
      recordedTime: json['recordedTime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'voucherNo': voucherNo,
      'expenseCategoryId': expenseCategoryId,
      'categoryName': categoryName,
      'amount': amount,
      'description': description,
      'expenseDate': expenseDate,
      'method': method,
      'reference': reference,
      'hasBill': hasBill,
      'status': status,
      'createdDate': createdDate,
      'requestedByName': requestedByName,
      'approvedByName': approvedByName,
      'instituteName': instituteName,
      'instituteAddress': instituteAddress,
      'instituteContact': instituteContact,
      'recordedByName': recordedByName,
      'recordedTime': recordedTime,
    };
  }
}
