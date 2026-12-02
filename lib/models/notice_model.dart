class NoticeModel {
  final String text;
  final String tone;
  final String module;

  const NoticeModel({
    required this.text,
    required this.tone,
    required this.module,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      text: json['text']?.toString() ?? '',
      tone: json['tone']?.toString() ?? 'normal',
      module: json['module']?.toString() ?? '',
    );
  }
}
