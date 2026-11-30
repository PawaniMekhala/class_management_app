import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/tute_provider.dart';
import '../../widgets/common/student_search_field.dart';

class DistributeTab extends StatefulWidget {
  const DistributeTab({super.key});

  @override
  DistributeTabState createState() => DistributeTabState();
}

class DistributeTabState extends State<DistributeTab>
    with AutomaticKeepAliveClientMixin {
  Timer? _searchDebounce;

  Map<String, dynamic>? _studentData;
  String _lastSearchQuery = '';

  bool _isSearching = false;
  String? _searchError;
  String? _issuingMaterialId;

  @override
  bool get wantKeepAlive => true;

  Future<void> refreshStudentMaterials() async {
    final query = _lastSearchQuery.trim();

    if (query.isEmpty || _isSearching || !mounted) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    try {
      final refreshed = await context.read<TuteProvider>().getStudentMaterials(
        query: query,
      );

      if (!mounted) return;

      setState(() {
        _studentData = refreshed;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _searchError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  // STUDENT SEARCH
  void _searchApiStudent(String query) {
    _searchDebounce?.cancel();

    if (query.trim().isEmpty) {
      setState(() {
        _studentData = null;
        _searchError = null;
        _isSearching = false;
        _lastSearchQuery = '';
      });
      return;
    }

    setState(() {
      _studentData = null;
      _searchError = null;
      _isSearching = true;
    });

    _lastSearchQuery = query.trim();
    _searchDebounce = Timer(
      const Duration(milliseconds: 500),
      () => _performStudentSearch(query.trim()),
    );
  }

  Future<void> _performStudentSearch(String query) async {
    try {
      final result = await context.read<TuteProvider>().getStudentMaterials(
        query: query,
      );

      if (!mounted) return;

      setState(() {
        _studentData = result;
        _searchError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _studentData = null;
        _searchError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic> _markMaterialReceived(
    Map<String, dynamic> student,
    String materialId,
  ) {
    final updatedStudent = Map<String, dynamic>.from(student);
    final updatedClasses = _mapList(student['classes']);

    updatedStudent['classes'] = updatedClasses.map((classItem) {
      final updatedClass = Map<String, dynamic>.from(classItem);
      final materials = _mapList(classItem['materials']);

      updatedClass['materials'] = materials.map((material) {
        final currentId = (material['materialId'] ?? material['id'] ?? '')
            .toString();

        if (currentId != materialId) return material;

        return {...material, 'received': true, 'isReceived': true};
      }).toList();

      return updatedClass;
    }).toList();

    return updatedStudent;
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '-';
    }

    final date = DateTime.tryParse(value.toString());

    if (date != null) {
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

    return value.toString();
  }

  // INDIVIDUAL DISTRIBUTION
  Future<void> _issueMaterial(Map<String, dynamic> material) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Materials',
    )) {
      return;
    }

    final student = _studentData;

    if (student == null || _issuingMaterialId != null) return;

    final materialId = (material['materialId'] ?? material['id'] ?? '')
        .toString();

    if (materialId.isEmpty) {
      AppMessageDialog.show(
        context,
        title: 'Missing Material ID',
        message: 'Material ID is missing from the API response.',
        type: AppMessageType.warning,
      );
      return;
    }

    final studentCode = (student['studentCode'] ?? student['studentNo'] ?? '')
        .toString();

    if (studentCode.isEmpty) {
      AppMessageDialog.show(
        context,
        title: 'Missing Student Code',
        message: 'Student code is missing from the API response.',
        type: AppMessageType.warning,
      );
      return;
    }

    final title = (material['title'] ?? material['materialTitle'] ?? 'Material')
        .toString();

    final studentName = (student['fullName'] ?? 'Student').toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Issue material?'),
        content: Text('Issue "$title" to $studentName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm Issue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _issuingMaterialId = materialId);

    try {
      await context.read<TuteProvider>().distributeTute(
        materialId: materialId,
        qrCode: studentCode,
      );

      if (!mounted) return;

      setState(() {
        _studentData = _markMaterialReceived(_studentData!, materialId);
      });

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Material issued successfully.',
        type: AppMessageType.success,
      );

      if (!mounted) return;

      try {
        final refreshed = await context
            .read<TuteProvider>()
            .getStudentMaterials(
              query: _lastSearchQuery.isNotEmpty
                  ? _lastSearchQuery
                  : studentCode,
            );

        if (!mounted) return;

        setState(() {
          _studentData = _markMaterialReceived(refreshed, materialId);
        });
      } catch (refreshError) {
        if (!mounted) return;

        await AppMessageDialog.show(
          context,
          title: 'Refresh Warning',
          message: 'Material was issued, but the latest details could not be refreshed.',
          type: AppMessageType.warning,
        );
      }
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Issue Material',
        message: 'Could not issue material: $error',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _issuingMaterialId = null);
      }
    }
  }

  // SELECT REISSUE REASON
  Future<String?> _showReissueReasonDialog() async {
    String selectedReason = 'Damaged';

    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Request Reissue'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select the reason for reissuing this material:'),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedReason,
                    decoration: const InputDecoration(
                      labelText: 'Reason',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                      DropdownMenuItem(
                        value: 'Damaged',
                        child: Text('Damaged'),
                      ),
                      DropdownMenuItem(
                        value: 'PrintingError',
                        child: Text('Printing Error'),
                      ),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedReason = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, selectedReason);
                  },
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // REQUEST MATERIAL REISSUE
  Future<void> _requestReissue(Map<String, dynamic> material) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Materials',
    )) {
      return;
    }

    if (_issuingMaterialId != null) return;

    final student = _studentData;

    if (student == null) return;

    final materialId = (material['materialId'] ?? material['id'] ?? '')
        .toString();

    final distributionId = (material['distributionId'] ?? '').toString();

    final studentId = (student['studentId'] ?? '').toString();

    if (distributionId.isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Distribution ID Missing',
        message:
            'The distribution ID is not available. '
            'Please refresh the student details and try again.',
        type: AppMessageType.warning,
      );
      return;
    }

    final reason = await _showReissueReasonDialog();

    if (reason == null || !mounted) return;

    setState(() {
      _issuingMaterialId = materialId;
    });

    try {
      final message = await context.read<TuteProvider>().requestReissue(
        distributionId: distributionId,
        reason: reason,
        materialId: materialId,
        studentId: studentId,
      );

      if (!mounted) return;

      // Refresh the student's materials and distribution history.
      try {
        final refreshed = await context
            .read<TuteProvider>()
            .getStudentMaterials(
              query: _lastSearchQuery.isNotEmpty
                  ? _lastSearchQuery
                  : (student['studentCode'] ?? student['studentNo'] ?? '')
                        .toString(),
            );

        if (!mounted) return;

        setState(() {
          _studentData = refreshed;
        });
      } catch (refreshError) {
        debugPrint('Reissue refresh warning: $refreshError');
      }

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Reissue Request',
        message: message,
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Request Reissue',
        message: 'Could not request reissue: $error',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _issuingMaterialId = null;
        });
      }
    }
  }

  // STUDENT DETAILS
  Widget _buildStudentDetails(Map<String, dynamic> student) {
    return Container(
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
            (student['fullName'] ?? 'Student').toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Student No: ${student['studentNo'] ?? '-'}',
            style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
          ),
          Text(
            'Student Code: ${student['studentCode'] ?? '-'}',
            style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
          ),
          if (student['gradeName'] != null)
            Text(
              'Grade: ${student['gradeName']}',
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
        ],
      ),
    );
  }

  // MATERIAL CARD
  Widget _buildMaterialCard(Map<String, dynamic> material) {
    final materialId = (material['materialId'] ?? material['id'] ?? '')
        .toString();

    final title = (material['title'] ?? material['materialTitle'] ?? 'Untitled')
        .toString();

    final unitNo = (material['unitNo'] ?? '').toString();
    final status = (material['status'] ?? 'Active').toString();

    final distributionId = (material['distributionId'] ?? '').toString();
    final receivedDate = (material['receivedDate'] ?? '').toString();

    final isReceived =
        material['received'] == true ||
        material['isReceived'] == true ||
        distributionId.isNotEmpty ||
        receivedDate.isNotEmpty;

    final isReleased =
        material['isReleased'] == true || material['eligible'] == true;

    final canIssue =
        materialId.isNotEmpty &&
        !isReceived &&
        status.toLowerCase() == 'active' &&
        isReleased;

    final isIssuing = _issuingMaterialId == materialId;

    final canCreateMaterial = context
        .watch<SelectedInstituteProvider>()
        .canCreateModule('Materials');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          if (unitNo.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Unit: $unitNo',
              style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isReceived ? Icons.check_circle : Icons.schedule,
                size: 14,
                color: isReceived ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 5),
              Text(
                isReceived ? 'Received' : 'Not received',
                style: TextStyle(
                  fontSize: 11,
                  color: isReceived ? Colors.green : Colors.orange,
                ),
              ),
              const Spacer(),
              if (canIssue && canCreateMaterial)
                FilledButton(
                  onPressed: isIssuing ? null : () => _issueMaterial(material),
                  child: isIssuing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Issue'),
                )
              else if (isReceived &&
                  distributionId.isNotEmpty &&
                  canCreateMaterial)
                FilledButton.tonal(
                  onPressed: isIssuing ? null : () => _requestReissue(material),
                  child: isIssuing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Reissue'),
                )
              else if (isReceived)
                const Text(
                  'Already issued',
                  style: TextStyle(fontSize: 11, color: Colors.green),
                )
              else
                const Text(
                  'Not available',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // CLASS MATERIALS
  Widget _buildStudentClasses(Map<String, dynamic> student) {
    final classes = _mapList(student['classes']);

    if (classes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 20),
        child: Center(
          child: Text('No class materials found for this student.'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: classes.map((classItem) {
        final materials = _mapList(classItem['materials']);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 8),
              child: Text(
                '${classItem['className'] ?? 'Class'}'
                ' (${classItem['classCode'] ?? ''})',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            if (materials.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text('No materials available for this class.'),
              ),
            ...materials.map(_buildMaterialCard),
          ],
        );
      }).toList(),
    );
  }

  // DISTRIBUTION HISTORY
  Widget _buildHistory(Map<String, dynamic> student) {
    final history = _mapList(student['history']);

    if (history.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 20, bottom: 8),
          child: Text(
            'DISTRIBUTION HISTORY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
        ),
        ...history.map((item) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
            ),
            title: Text(
              (item['materialTitle'] ?? item['title'] ?? 'Material').toString(),
              style: const TextStyle(fontSize: 12),
            ),
            subtitle: Text(
              _formatDate(item['distributedDate'] ?? item['releaseDate']),
              style: const TextStyle(fontSize: 11),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final student = _studentData;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Scan QR or enter student no. / code',
          style: TextStyle(fontSize: 11, color: AppColors.authIcon),
        ),
        const SizedBox(height: 6),

        // Reuses the original search UI and QR scanner.
        StudentSearchField(
          students: const [],
          onResultsChanged: (_) {},
          onApiSearch: _searchApiStudent,
        ),

        if (_isSearching) ...[
          const SizedBox(height: 20),
          const Center(child: CircularProgressIndicator()),
        ],

        if (_searchError != null) ...[
          const SizedBox(height: 12),
          Text(
            _searchError!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],

        if (student != null) ...[
          const SizedBox(height: 16),
          _buildStudentDetails(student),
          _buildStudentClasses(student),
          _buildHistory(student),
        ],

        if (!_isSearching &&
            student == null &&
            _searchError == null &&
            _lastSearchQuery.isEmpty) ...[
          const SizedBox(height: 28),
          const Center(
            child: Text(
              'Search and select a student to view tutes.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}
