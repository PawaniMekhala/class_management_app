import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/student_status_service.dart';
import '../../models/student_detail_model.dart';

class ManageStudentStatusDialog extends StatefulWidget {
  final StudentDetailModel student;

  const ManageStudentStatusDialog({super.key, required this.student});

  @override
  State<ManageStudentStatusDialog> createState() =>
      _ManageStudentStatusDialogState();
}

class _ManageStudentStatusDialogState extends State<ManageStudentStatusDialog> {
  final StudentStatusService _statusService = StudentStatusService();

  static const List<String> _statuses = ['Active', 'Suspended', 'Inactive'];

  late String _selectedStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    final currentStatus = widget.student.instituteRegistration.status;

    _selectedStatus = _statuses.contains(currentStatus)
        ? currentStatus
        : 'Active';
  }

  Future<void> _updateStatus() async {
    final currentStatus = widget.student.instituteRegistration.status;

    if (_isUpdating || _selectedStatus == currentStatus) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Status Change'),
        content: Text(
          'Are you sure you want to change '
          '${widget.student.name}\'s status '
          'from $currentStatus to $_selectedStatus?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _isUpdating = true);

    try {
      final message = await _statusService.setStudentStatus(
        studentId: widget.student.studentUuid,
        status: _selectedStatus,
      );

      if (!mounted) return;

      Navigator.pop(context, message);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStatus = widget.student.instituteRegistration.status;

    return PopScope(
      canPop: !_isUpdating,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Manage Student Status',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.student.name,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.authHeading,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Current status: $currentStatus',
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select new status',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.authHeading,
              ),
            ),
            const SizedBox(height: 8),

            RadioGroup<String>(
              groupValue: _selectedStatus,
              onChanged: (value) {
                if (_isUpdating || value == null) return;

                setState(() {
                  _selectedStatus = value;
                });
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _statuses.map((status) {
                  return RadioListTile<String>(
                    title: Text(status, style: const TextStyle(fontSize: 13)),
                    value: status,
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    enabled: !_isUpdating,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isUpdating ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isUpdating || _selectedStatus == currentStatus
                ? null
                : _updateStatus,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: _isUpdating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Update Status'),
          ),
        ],
      ),
    );
  }
}
