class ModulePermissionModel {
  final String module;
  final bool canView;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;
  final bool canApprove;

  const ModulePermissionModel({
    required this.module,
    required this.canView,
    required this.canCreate,
    required this.canEdit,
    required this.canDelete,
    required this.canApprove,
  });

  factory ModulePermissionModel.fromJson(Map<String, dynamic> json) {
    return ModulePermissionModel(
      module: json['module']?.toString() ?? '',
      canView: json['canView'] == true,
      canCreate: json['canCreate'] == true,
      canEdit: json['canEdit'] == true,
      canDelete: json['canDelete'] == true,
      canApprove: json['canApprove'] == true,
    );
  }
}
