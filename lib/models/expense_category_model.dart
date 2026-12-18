class ExpenseCategoryModel {
  final String id;
  final String name;
  final bool isSystem;
  final int sortOrder;
  final int expenseCount;

  const ExpenseCategoryModel({
    required this.id,
    required this.name,
    required this.isSystem,
    required this.sortOrder,
    required this.expenseCount,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isSystem: json['isSystem'] == true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      expenseCount: (json['expenseCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isSystem': isSystem,
      'sortOrder': sortOrder,
      'expenseCount': expenseCount,
    };
  }
}
