import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/class_api_service.dart';
import '../../models/class_model.dart';
import '../../models/tute_model.dart';
import '../../providers/tute_provider.dart';

class BulkTuteDistributionScreen extends StatefulWidget {
  final TuteModel tute;
  final InstituteClass instituteClass;

  const BulkTuteDistributionScreen({
    super.key,
    required this.tute,
    required this.instituteClass,
  });

  @override
  State<BulkTuteDistributionScreen> createState() =>
      _BulkTuteDistributionScreenState();
}

class _BulkTuteDistributionScreenState
    extends State<BulkTuteDistributionScreen> {
  final ClassApiService _classApiService = ClassApiService();
  final Set<String> _selectedStudentIds = {};

  List<Map<String, dynamic>> _sessions = [];
  Map<String, dynamic>? _selectedSession;

  bool _isLoadingSessions = true;
  String? _sessionLoadError;
  bool _isSubmitting = false;

  bool get _isArchived => widget.tute.status == TuteStatus.archived;

  String get _materialId => widget.tute.apiId;

  String get _classId =>
      (widget.tute.classApiId.isNotEmpty
          ? widget.tute.classApiId
          : widget.instituteClass.apiId) ??
      '';

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  DateTime? _parseSessionDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final input = value.trim();

    final isoDate = DateTime.tryParse(input);
    if (isoDate != null) return isoDate;

    final parts = input.split(' ');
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

  Future<void> _loadSessions() async {
    try {
      final now = DateTime.now();

      final from = now.subtract(const Duration(days: 30));
      final to = now.add(const Duration(days: 31));

      final fromDate =
          '${from.year}-${from.month.toString().padLeft(2, '0')}-${from.day.toString().padLeft(2, '0')}';

      final toDate =
          '${to.year}-${to.month.toString().padLeft(2, '0')}-${to.day.toString().padLeft(2, '0')}';

      final sessions = await _classApiService.getSessions(
        from: fromDate,
        to: toDate,
        classId: _classId,
      );

      if (!mounted) return;

      sessions.sort((a, b) {
        final dateA = _parseSessionDate(a['sessionDate']?.toString());
        final dateB = _parseSessionDate(b['sessionDate']?.toString());

        if (dateA == null || dateB == null) return 0;

        final dateComparison = dateB.compareTo(dateA);
        if (dateComparison != 0) return dateComparison;

        return (b['startTime'] ?? '').toString().compareTo(
          (a['startTime'] ?? '').toString(),
        );
      });

      final todaySessions = sessions.where((session) {
        final date = _parseSessionDate(session['sessionDate']?.toString());

        return date != null &&
            date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      }).toList();

      setState(() {
        _sessions = sessions;
        _isLoadingSessions = false;
        _sessionLoadError = null;

        if (todaySessions.length == 1) {
          _selectedSession = todaySessions.first;
        }
      });

      if (_selectedSession != null) {
        await _loadRoster();
      } else if (sessions.isNotEmpty) {
        await _loadRoster();
      } else {
        await _loadRoster();
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingSessions = false;
        _sessionLoadError = error.toString();
      });
    }
  }

  Future<void> _loadRoster() async {
    if (_materialId.isEmpty) return;

    try {
      await context.read<TuteProvider>().loadRoster(
        materialId: _materialId,
        classSessionId: _selectedSession?['id']?.toString(),
      );

      if (!mounted) return;

      setState(() {
        _selectedStudentIds.clear();
      });
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Load Roster',
        message: error.toString(),
        type: AppMessageType.error,
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _sessionLabel(Map<String, dynamic> session) {
    final date = _parseSessionDate(session['sessionDate']?.toString());
    final start = session['startTime']?.toString() ?? '';
    final end = session['endTime']?.toString() ?? '';
    final hall = session['hallName']?.toString() ?? '';

    return '${_formatDate(date)}  $start - $end  ($hall)';
  }

  List<Map<String, dynamic>> get _roster {
    return context.read<TuteProvider>().rosterStudents;
  }

  int get _receivedCount =>
      _roster.where((student) => student['received'] == true).length;

  int get _pendingCount => _roster.length - _receivedCount;

  Future<void> _selectSession(Map<String, dynamic>? session) async {
    if (session == null) return;

    setState(() {
      _selectedSession = session;
      _selectedStudentIds.clear();
    });

    await _loadRoster();
  }

  void _selectPresent() {
    if (_selectedSession == null) {
      AppMessageDialog.show(
        context,
        title: 'Select Session',
        message: 'Please select a class session first.',
        type: AppMessageType.warning,
      );
      return;
    }

    setState(() {
      _selectedStudentIds
        ..clear()
        ..addAll(
          _roster
              .where(
                (student) =>
                    student['present'] == true && student['received'] != true,
              )
              .map((student) => student['studentId']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );
    });

    if (_selectedStudentIds.isEmpty) {
      AppMessageDialog.show(
        context,
        title: 'No Pending Students',
        message: 'No present students are pending for this material.',
        type: AppMessageType.info,
      );
    }
  }

  void _selectAllPending() {
    setState(() {
      _selectedStudentIds
        ..clear()
        ..addAll(
          _roster
              .where((student) => student['received'] != true)
              .map((student) => student['studentId']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );
    });
  }

  Widget _buildSessionSelector() {
    if (_isLoadingSessions) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_sessionLoadError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Unable to load class sessions: $_sessionLoadError',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_sessions.isEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.profileDivider),
        ),
        child: const Text(
          'No backend class sessions are available for this class.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CLASS SESSION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _selectedSession?['id']?.toString(),
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.event, color: AppColors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            hint: const Text(
              'Select a class session',
              style: TextStyle(fontSize: 12),
            ),
            items: _sessions.map((session) {
              return DropdownMenuItem<String>(
                value: session['id']?.toString(),
                child: Text(
                  _sessionLabel(session),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: (sessionId) {
              final selected = _sessions.firstWhere(
                (session) => session['id']?.toString() == sessionId,
              );
              _selectSession(selected);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTuteDetails() {
    final rosterLoading = context.watch<TuteProvider>().isRosterLoading;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.tute.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.tute.className.isNotEmpty ? widget.tute.className : widget.instituteClass.name}'
            ' · ${widget.tute.unitName}',
            style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.tute.materialType} · Released ${_formatDate(widget.tute.releaseDate)}',
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                rosterLoading
                    ? 'Loading roster...'
                    : '$_receivedCount/${_roster.length} received',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                rosterLoading
                    ? ''
                    : _roster.isEmpty
                    ? 'No students'
                    : _pendingCount == 0
                    ? 'Fully Distributed'
                    : '$_pendingCount pending',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _roster.isEmpty
                      ? Colors.grey
                      : _pendingCount == 0
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ],
          ),
          if (_isArchived) ...[
            const SizedBox(height: 12),
            const Text(
              'Archived — View only',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectionActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _selectedSession == null ? null : _selectPresent,
              child: const Text(
                'Select present',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: OutlinedButton(
              onPressed: _selectAllPending,
              child: const Text(
                'Select all pending',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            onPressed: () {
              setState(() => _selectedStudentIds.clear());
            },
            child: const Text('Clear', style: TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final studentId = student['studentId']?.toString() ?? '';
    final studentName = student['studentName']?.toString() ?? '';
    final studentCode =
        student['studentCode']?.toString() ??
        student['studentNo']?.toString() ??
        '';
    final hasReceived = student['received'] == true;
    final isPresent = student['present'] == true;
    final isSelected = _selectedStudentIds.contains(studentId);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.profileDivider,
          ),
        ),
        child: CheckboxListTile(
          value: isSelected,
          onChanged: studentId.isEmpty || hasReceived
              ? null
              : (value) {
                  setState(() {
                    if (value == true) {
                      _selectedStudentIds.add(studentId);
                    } else {
                      _selectedStudentIds.remove(studentId);
                    }
                  });
                },
          activeColor: AppColors.primary,
          controlAffinity: ListTileControlAffinity.trailing,
          title: Text(
            studentName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studentCode,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.authIcon,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPresent
                          ? Icons.check_circle
                          : Icons.remove_circle_outline,
                      size: 14,
                      color: isPresent ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isPresent ? 'Present in selected session' : 'Not present',
                      style: TextStyle(
                        fontSize: 11,
                        color: isPresent ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasReceived ? Icons.check_circle : Icons.schedule,
                      size: 14,
                      color: hasReceived ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      hasReceived ? 'Received' : 'Not Received',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: hasReceived ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    final canSubmit =
        _selectedStudentIds.isNotEmpty &&
        _selectedSession != null &&
        !_isSubmitting;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: canSubmit ? _confirmDistribution : null,
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text('Distribute (${_selectedStudentIds.length})'),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDistribution() async {
    if (_selectedSession == null) return;

    final sessionId = _selectedSession!['id']?.toString() ?? '';

    if (sessionId.isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Invalid Session',
        message: 'The selected session has no valid ID.',
        type: AppMessageType.warning,
      );
      return;
    }

    final shouldProceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Distribution'),
        content: Text(
          'Distribute ${widget.tute.name} to '
          '${_selectedStudentIds.length} student(s) '
          'for the selected class session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (shouldProceed != true || !mounted) return;

    setState(() => _isSubmitting = true);

    try {
      final result = await context.read<TuteProvider>().bulkDistribute(
        materialId: _materialId,
        classSessionId: sessionId,
        studentIds: _selectedStudentIds.toList(),
      );

      if (!mounted) return;

      final issued = result['issued'] ?? _selectedStudentIds.length;
      final skipped = result['skipped'] ?? 0;

      Navigator.pop(context, {
        'success': true,
        'message':
            'Distribution completed successfully! '
            'Issued: $issued, Skipped: $skipped.',
      });
    } catch (error) {
      if (!mounted) return;

      Navigator.pop(context, {
        'success': false,
        'message': 'Distribution failed: $error',
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TuteProvider>();
    final students = provider.rosterStudents;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: const Text(
          'Bulk Distribution',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTuteDetails(),
          _buildSessionSelector(),
          if (!_isArchived) _buildSelectionActions(),
          const SizedBox(height: 8),
          Expanded(
            child: provider.isRosterLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.errorMessage != null && students.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Unable to load student roster: ${provider.errorMessage}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : students.isEmpty
                ? const Center(
                    child: Text('No students found for this material.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: students.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _buildStudentCard(students[index]),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _isArchived ? null : _buildBottomButton(),
    );
  }
}
