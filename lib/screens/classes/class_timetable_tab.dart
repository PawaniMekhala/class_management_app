import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/hall_service.dart';
import '../../core/services/class_api_service.dart';
import '../../models/hall_model.dart';
import '../../providers/selected_institute_provider.dart';

import 'package:provider/provider.dart';

class ClassTimetableTab extends StatefulWidget {
  const ClassTimetableTab({super.key});

  @override
  State<ClassTimetableTab> createState() => _ClassTimetableTabState();
}

class _ClassTimetableTabState extends State<ClassTimetableTab> {
  final ClassApiService _classApiService = ClassApiService();

  late DateTime _weekStart;

  List<HallModel> _halls = [];
  List<Map<String, dynamic>> _sessions = [];

  String? _selectedHallId;
  int? _loadedInstituteId;

  bool _isLoading = false;
  bool _isLoadingHalls = true;
  String? _errorMessage;

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  DateTime? _parseApiSessionDate(String value) {
    try {
      final parts = value.trim().split(' ');

      if (parts.length != 3) return null;

      final day = int.parse(parts[0]);
      final year = int.parse(parts[2]);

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

      if (month == null) return null;

      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();
    final normalized = DateTime(today.year, today.month, today.day);

    _weekStart = normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final instituteProvider = context.watch<SelectedInstituteProvider>();
    final instituteId = instituteProvider.selectedInstituteId;
    final canViewClasses = instituteProvider.canViewModule('Classes');

    if (!canViewClasses) {
      _loadedInstituteId = null;
      _selectedHallId = null;
      _halls = [];
      _sessions = [];
      _isLoading = false;
      _isLoadingHalls = false;
      return;
    }

    if (_loadedInstituteId != instituteId) {
      _loadedInstituteId = instituteId;
      _selectedHallId = null;
      _halls = [];
      _sessions = [];
      _isLoadingHalls = true;

      _loadHalls(instituteId);
      _loadSessions();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _date(DateTime date) {
    return '${date.day} ${_months[date.month - 1]}';
  }

  String _time(String value) {
    final parts = value.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];

    return '${hour % 12 == 0 ? 12 : hour % 12}:$minute '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  Future<void> _loadHalls(int instituteId) async {
    try {
      final halls = await HallService().getHalls(instituteId);

      if (!mounted || _loadedInstituteId != instituteId) return;

      setState(() {
        _halls = halls;
        _isLoadingHalls = false;
      });
    } catch (error) {
      if (!mounted || _loadedInstituteId != instituteId) return;

      setState(() {
        _isLoadingHalls = false;
      });

      debugPrint('TIMETABLE HALL ERROR: $error');
    }
  }

  Future<void> _loadSessions() async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Classes')) {
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final end = _weekStart.add(const Duration(days: 6));

    try {
      final sessions = await _classApiService.getSessions(
        from: _formatDate(_weekStart),
        to: _formatDate(end),
        hallId: _selectedHallId,
      );

      if (!mounted ||
          !context.read<SelectedInstituteProvider>().canViewModule('Classes')) {
        return;
      }

      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  void _changeWeek(int direction) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * direction));
    });

    _loadSessions();
  }

  @override
  Widget build(BuildContext context) {
    final canViewClasses = context
        .watch<SelectedInstituteProvider>()
        .canViewModule('Classes');

    if (!canViewClasses) {
      return const Center(
        child: Text('You do not have permission to view the timetable.'),
      );
    }
    final end = _weekStart.add(const Duration(days: 6));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => _changeWeek(-1),
                icon: const Icon(Icons.chevron_left, color: AppColors.primary),
              ),
              Expanded(
                child: Text(
                  '${_date(_weekStart)} – ${_date(end)} ${end.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authHeading,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _changeWeek(1),
                icon: const Icon(Icons.chevron_right, color: AppColors.primary),
              ),
            ],
          ),
        ),

        SizedBox(
          height: 43,
          child: _isLoadingHalls
              ? const Center(
                  child: SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  children: [
                    _hallChip('All halls', null),
                    for (final hall in _halls) _hallChip(hall.name, hall.id),
                  ],
                ),
        ),

        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _loadSessions,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                  children: [
                    for (var offset = 0; offset < 7; offset++)
                      _buildDay(_weekStart.add(Duration(days: offset))),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _hallChip(String label, String? hallId) {
    final selected = _selectedHallId == hallId;

    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        selected: selected,
        selectedColor: AppColors.moduleIconBackground,
        onSelected: (_) {
          setState(() {
            _selectedHallId = hallId;
          });

          _loadSessions();
        },
      ),
    );
  }

  Widget _buildDay(DateTime date) {
    final entries = _sessions.where((session) {
      final rawDate = session['sessionDate']?.toString();

      if (rawDate == null || rawDate.isEmpty) {
        return false;
      }

      final sessionDate =
          DateTime.tryParse(rawDate) ?? _parseApiSessionDate(rawDate);

      if (sessionDate == null) {
        return false;
      }

      return sessionDate.year == date.year &&
          sessionDate.month == date.month &&
          sessionDate.day == date.day;
    }).toList();

    entries.sort((a, b) {
      return (a['startTime'] ?? '').toString().compareTo(
        (b['startTime'] ?? '').toString(),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            '${_days[date.weekday - 1]}, ${_date(date)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        for (final entry in entries)
          Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                right: BorderSide(color: AppColors.primary, width: 3),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 75,
                  child: Text(
                    '${_time(entry['startTime'].toString())}\n'
                    '${_time(entry['endTime'].toString())}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.authHeading,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry['className']?.toString() ?? 'Unnamed class',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.authHeading,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${entry['hallName'] ?? 'Unknown hall'} · '
                        '${entry['teacherName'] ?? 'Unassigned'}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.authIcon,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
