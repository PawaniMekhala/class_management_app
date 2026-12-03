import '../../models/class_api_model.dart';
import '../../models/class_model.dart';

class ClassMapper {
  static InstituteClass fromApi(ClassApiModel api) {
    return InstituteClass(
      id: 0, // temporary because your old model uses int id
      instituteId: 0,
      apiId: api.id,
      code: api.classCode,
      name: api.name,

      level: api.educationCategory,

      grade: api.gradeName,

      subject: api.subjectName,

      subjectId: int.tryParse(api.subjectId),

      teacherId: api.teachers.isNotEmpty
          ? int.tryParse(api.teachers.first.teacherId)
          : null,

      maxStudents: api.maxStudents,

      startDate: _parseDate(api.startDate),

      status: api.status.toLowerCase(),

      teachers: api.teachers.map((teacher) {
        return ClassTeacher(
          id: 0,
          name: teacher.fullName,
          role: teacher.isPrimary ? 'Main teacher' : 'Assistant teacher',
        );
      }).toList(),

      slots: api.schedules.map((schedule) {
        return ClassSlot(
          weekday: _dayToNumber(schedule.dayOfWeek),

          startTime: schedule.startTime.substring(0, 5),

          endTime: schedule.endTime.substring(0, 5),

          hallId: 0,

          hallName: schedule.hallName,
        );
      }).toList(),
    );
  }

  static DateTime _parseDate(String value) {
    try {
      final parts = value.split(' ');

      final day = int.parse(parts[0]);

      final month = _monthNumber(parts[1]);

      final year = int.parse(parts[2]);

      return DateTime(year, month, day);
    } catch (_) {
      return DateTime.now();
    }
  }

  static int _monthNumber(String month) {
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

    return months[month] ?? 1;
  }

  static int _dayToNumber(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return 1;

      case 'tuesday':
        return 2;

      case 'wednesday':
        return 3;

      case 'thursday':
        return 4;

      case 'friday':
        return 5;

      case 'saturday':
        return 6;

      case 'sunday':
        return 7;

      default:
        return 1;
    }
  }
}
