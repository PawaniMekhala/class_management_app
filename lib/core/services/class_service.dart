import '../../models/class_model.dart';

class ClassService {
  static final List<InstituteClass> _classes = [
    InstituteClass(
      id: 1,
      instituteId: 1,
      code: 'SIPGAM-CL0001',
      name: '2027 A/L Combined Maths (Theory)',
      level: 'Advanced Level',
      grade: 'Grade 12',
      subject: 'Combined Mathematics',
      maxStudents: 150,
      paymentPlanName: 'A/L monthly fee',
      startDate: DateTime(2026, 9, 1),
      slots: [
        // ClassSlot(
        //   weekday: DateTime.monday,
        //   startTime: '07:00',
        //   endTime: '18:00',
        //   hallId: 4,
        //   hallName: 'Main Hall',
        // ),
        // Temporary slot for attendance testing
        ClassSlot(
          weekday: DateTime.now().weekday,
          startTime:
              '${DateTime.now().hour.toString().padLeft(2, '0')}:'
              '${DateTime.now().minute.toString().padLeft(2, '0')}',
          endTime:
              '${DateTime.now().add(const Duration(hours: 2)).hour.toString().padLeft(2, '0')}:'
              '${DateTime.now().minute.toString().padLeft(2, '0')}',
          hallId: 1,
          hallName: 'Hall 1',
        ),
        ClassSlot(
          weekday: 6,
          startTime: '06:00',
          endTime: '12:00',
          hallId: 4,
          hallName: 'Main Hall',
        ),
      ],
      teachers: const [ClassTeacher(id: 1, name: 'Prasad Wijesinghe')],
      students: const [
        ClassStudent(
          id: 6,
          name: 'Kavindu Perera',
          studentCode: 'SIPGAM-ST0002',
          paymentPlan: 'A/L monthly fee',
          outstandingAmount: 1800,
        ),
        ClassStudent(
          id: 7,
          name: 'Nethmi Silva',
          studentCode: 'SIPGAM-ST0001',
          paymentPlan: 'A/L monthly fee',
          outstandingAmount: 2000,
        ),
      ],
    ),
    InstituteClass(
      id: 2,
      instituteId: 1,
      code: 'SIPGAM-CL0002',
      name: '2027 A/L Physics',
      level: 'Advanced Level',
      grade: 'Grade 12',
      subject: 'Physics',
      maxStudents: 60,
      startDate: DateTime(2026, 9, 1),
      slots: const [
        ClassSlot(
          weekday: 7,
          startTime: '08:00',
          endTime: '11:00',
          hallId: 2,
          hallName: 'Hall A',
        ),
      ],
      teachers: const [ClassTeacher(id: 1, name: 'Prasad Wijesinghe')],
    ),
    InstituteClass(
      id: 3,
      instituteId: 1,
      code: 'SIPGAM-CL0003',
      name: '2026 A/L Chemistry (Revision)',
      level: 'Advanced Level',
      grade: 'Grade 13',
      subject: 'Chemistry',
      maxStudents: 60,
      startDate: DateTime(2026, 9, 1),
      slots: const [
        ClassSlot(
          weekday: 6,
          startTime: '13:00',
          endTime: '16:00',
          hallId: 3,
          hallName: 'Hall B',
        ),
      ],
      teachers: const [ClassTeacher(id: 2, name: 'Anoma Herath')],
    ),
    InstituteClass(
      id: 4,
      instituteId: 1,
      code: 'SIPGAM-CL0004',
      name: '2026 A/L Biology (Revision)',
      level: 'Advanced Level',
      grade: 'Grade 13',
      subject: 'Biology',
      maxStudents: 60,
      startDate: DateTime(2026, 9, 1),
      slots: const [
        ClassSlot(
          weekday: 7,
          startTime: '13:00',
          endTime: '16:00',
          hallId: 3,
          hallName: 'Hall B',
        ),
      ],
      teachers: const [ClassTeacher(id: 2, name: 'Anoma Herath')],
    ),
  ];

  Future<List<InstituteClass>> getClasses(int instituteId) async {
    // TO DO BACKEND:
    // GET /api/institutes/{instituteId}/classes
    await Future.delayed(const Duration(milliseconds: 250));
    return _classes.where((item) => item.instituteId == instituteId).toList();
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');

    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  bool _dateRangesOverlap(
    DateTime startA,
    DateTime? endA,
    DateTime startB,
    DateTime? endB,
  ) {
    final aStart = DateTime(startA.year, startA.month, startA.day);
    final bStart = DateTime(startB.year, startB.month, startB.day);

    final aEnd = endA == null
        ? null
        : DateTime(endA.year, endA.month, endA.day);

    final bEnd = endB == null
        ? null
        : DateTime(endB.year, endB.month, endB.day);

    return (aEnd == null || !aEnd.isBefore(bStart)) &&
        (bEnd == null || !bEnd.isBefore(aStart));
  }

  String? checkHallConflict({
    required int instituteId,
    required ClassSlot newSlot,
    required DateTime startDate,
    DateTime? endDate,
    int? excludeClassId,
  }) {
    for (final existingClass in _classes) {
      if (existingClass.instituteId != instituteId) continue;
      if (existingClass.id == excludeClassId) continue;
      if (existingClass.status.toLowerCase() != 'active') continue;

      if (!_dateRangesOverlap(
        startDate,
        endDate,
        existingClass.startDate,
        existingClass.endDate,
      )) {
        continue;
      }

      for (final existingSlot in existingClass.slots) {
        if (existingSlot.hallId != newSlot.hallId) continue;
        if (existingSlot.weekday != newSlot.weekday) continue;

        final newStart = _timeToMinutes(newSlot.startTime);
        final newEnd = _timeToMinutes(newSlot.endTime);
        final existingStart = _timeToMinutes(existingSlot.startTime);
        final existingEnd = _timeToMinutes(existingSlot.endTime);

        if (newStart < existingEnd && newEnd > existingStart) {
          return '${newSlot.hallName} is already allocated to '
              '${existingClass.name} from '
              '${existingSlot.startTime} to ${existingSlot.endTime}. '
              'Please choose another hall or change the schedule.';
        }
      }
    }

    return null;
  }

  Future<InstituteClass> createClass(InstituteClass item) async {
    // TO DO BACKEND:
    // POST /api/institutes/{item.instituteId}/classes
    // Backend must validate hall/teacher schedule conflicts.

    await Future.delayed(const Duration(milliseconds: 250));

    if (item.endDate != null && item.endDate!.isBefore(item.startDate)) {
      throw Exception('End date cannot be before start date.');
    }

    for (final slot in item.slots) {
      final conflict = checkHallConflict(
        instituteId: item.instituteId,
        newSlot: slot,
        startDate: item.startDate,
        endDate: item.endDate,
      );

      if (conflict != null) {
        throw Exception(conflict);
      }
    }

    // Check conflicts between slots within the new class.
    for (var i = 0; i < item.slots.length; i++) {
      for (var j = i + 1; j < item.slots.length; j++) {
        final first = item.slots[i];
        final second = item.slots[j];

        if (first.hallId == second.hallId &&
            first.weekday == second.weekday &&
            _timeToMinutes(first.startTime) < _timeToMinutes(second.endTime) &&
            _timeToMinutes(first.endTime) > _timeToMinutes(second.startTime)) {
          throw Exception(
            '${first.hallName} has overlapping slots '
            'in this class. Please change the schedule.',
          );
        }
      }
    }

    final id = _classes.isEmpty
        ? 1
        : _classes.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;

    final created = item.copyWith(id: id);
    _classes.add(created);
    return created;
  }

  Future<InstituteClass> getClass(int instituteId, int classId) async {
    // TO DO BACKEND:
    // GET /api/institutes/{instituteId}/classes/{classId}
    return _classes.firstWhere(
      (item) => item.instituteId == instituteId && item.id == classId,
    );
  }

  Future<InstituteClass> updateClass(InstituteClass updatedClass) async {
    // TO DO BACKEND:
    // PUT /api/institutes/{updatedClass.instituteId}/classes/{updatedClass.id}

    await Future.delayed(const Duration(milliseconds: 250));

    // Find the existing class.
    final index = _classes.indexWhere(
      (item) =>
          item.id == updatedClass.id &&
          item.instituteId == updatedClass.instituteId,
    );

    if (index == -1) {
      throw Exception('Class not found');
    }

    // Update the existing class in demo memory.
    _classes[index] = updatedClass;

    return updatedClass;
  }

  Future<InstituteClass> enrollStudent(
    InstituteClass classItem,
    ClassStudent student,
  ) async {
    // TO DO BACKEND:
    // POST /api/institutes/{classItem.instituteId}/classes/{classItem.id}/enrollments

    // Always retrieve the latest class data.
    final currentClass = await getClass(classItem.instituteId, classItem.id);

    // Check if the student is already enrolled.
    final alreadyEnrolled = currentClass.students.any(
      (existingStudent) => existingStudent.id == student.id,
    );

    if (alreadyEnrolled) {
      throw Exception('Student is already enrolled in this class.');
    }

    // Check whether the class has available seats.
    if (currentClass.students.length >= currentClass.maxStudents) {
      throw Exception('This class is full.');
    }

    // Create an updated student list.
    final updatedStudents = [...currentClass.students, student];

    // Update the class without changing other details.
    final updatedClass = currentClass.copyWith(students: updatedStudents);

    // Save the updated class.
    return await updateClass(updatedClass);
  }

  List<ClassSession> generateSessions(
    InstituteClass item,
    DateTime from,
    DateTime to,
  ) {
    final sessions = <ClassSession>[];

    for (
      var day = DateTime(from.year, from.month, from.day);
      !day.isAfter(to);
      day = day.add(const Duration(days: 1))
    ) {
      if (day.isBefore(item.startDate)) continue;
      if (item.endDate != null && day.isAfter(item.endDate!)) continue;

      for (final slot in item.slots) {
        if (slot.weekday == day.weekday) {
          sessions.add(
            ClassSession(
              date: day,
              startTime: slot.startTime,
              endTime: slot.endTime,
              hallName: slot.hallName,
            ),
          );
        }
      }
    }

    return sessions;
  }
}
