enum TuteStatus { active, archived }

enum TuteType { tute, material }

class TuteModel {
  // Existing local fields retained for compatibility.
  final int id;
  final int instituteId;
  final int classId;

  final String name;
  final String unitName;
  final DateTime releaseDate;

  final TuteType type;
  final String? description;

  final String? attachmentName;
  final String? attachmentPath;
  final int? attachmentSize;

  TuteStatus status;

  // Backend API fields.
  final String apiId;
  final String classApiId;
  final String classCode;
  final String className;
  final String subjectId;
  final String subjectName;
  final String materialType;
  final bool hasFile;
  final bool isReleased;
  final int eligible;
  final int received;
  final int pending;

  TuteModel({
    required this.id,
    required this.instituteId,
    required this.classId,
    required this.name,
    required this.unitName,
    required this.releaseDate,
    this.type = TuteType.tute,
    this.description,
    this.attachmentName,
    this.attachmentPath,
    this.attachmentSize,
    this.status = TuteStatus.active,
    this.apiId = '',
    this.classApiId = '',
    this.classCode = '',
    this.className = '',
    this.subjectId = '',
    this.subjectName = '',
    this.materialType = 'Tute',
    this.hasFile = false,
    this.isReleased = false,
    this.eligible = 0,
    this.received = 0,
    this.pending = 0,
  });

  factory TuteModel.fromJson(Map<String, dynamic> json, {int instituteId = 0}) {
    final statusValue = json['status']?.toString().toLowerCase() ?? 'active';

    final materialTypeValue = json['materialType']?.toString() ?? 'Tute';

    return TuteModel(
      id: 0,
      instituteId: instituteId,
      classId: 0,
      apiId: json['id']?.toString() ?? '',
      classApiId: json['classId']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      subjectId: json['subjectId']?.toString() ?? '',
      subjectName: json['subjectName']?.toString() ?? '',
      name: json['title']?.toString() ?? '',
      unitName: json['unitNo']?.toString() ?? '',
      releaseDate: _parseDate(json['releaseDate']),
      materialType: materialTypeValue,
      type: materialTypeValue.toLowerCase() == 'tute'
          ? TuteType.tute
          : TuteType.material,
      description: json['description']?.toString(),
      status: statusValue == 'archived'
          ? TuteStatus.archived
          : TuteStatus.active,
      hasFile: json['hasFile'] == true,
      isReleased: json['isReleased'] == true,
      eligible: _toInt(json['eligible']),
      received: _toInt(json['received']),
      pending: _toInt(json['pending']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return DateTime.now();
    }

    final text = value.toString().trim();

    final parsed = DateTime.tryParse(text);
    if (parsed != null) return parsed;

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

      final day = int.tryParse(parts[0]);
      final month = months[parts[1]];
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return DateTime.now();
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
