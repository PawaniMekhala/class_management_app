import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';

import 'dart:io';
import 'dart:typed_data';

import '../../widgets/buttons/primary_button.dart';

import 'package:file_saver/file_saver.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/mappers/class_mapper.dart';
import '../../core/theme/app_colors.dart';
import '../../models/tute_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/tute_provider.dart';
import 'bulk_tute_distribution_screen.dart';
import 'new_tute_screen.dart';

class TuteDetailsScreen extends StatefulWidget {
  final TuteModel tute;

  const TuteDetailsScreen({super.key, required this.tute});

  @override
  State<TuteDetailsScreen> createState() => _TuteDetailsScreenState();
}

class _TuteDetailsScreenState extends State<TuteDetailsScreen> {
  late TuteModel _tute;
  bool _isDeleting = false;
  bool _isFileBusy = false;

  @override
  void initState() {
    super.initState();
    _tute = widget.tute;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClassProvider>().loadApiClasses();
    });
  }

  String _formatDate(DateTime date) {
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

  Future<void> _editTute() async {
    if (!context.read<SelectedInstituteProvider>().canEditModule('Materials')) {
      return;
    }
    final classProvider = context.read<ClassProvider>();
    final tuteProvider = context.read<TuteProvider>();

    debugPrint('========== EDIT TUTE CLICKED ==========');
    debugPrint('Details screen tute title: ${_tute.name}');
    debugPrint('Details screen API ID: ${_tute.apiId}');
    debugPrint('Passing tute to NewTuteScreen...');

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<ClassProvider>.value(value: classProvider),
            ChangeNotifierProvider<TuteProvider>.value(value: tuteProvider),
          ],
          child: NewTuteScreen(tute: _tute),
        ),
      ),
    );

    debugPrint('========== NEW TUTE SCREEN RETURNED ==========');
    debugPrint('Navigation result: $result');

    if (!mounted || result != true) return;

    final updated = tuteProvider.tutes.where(
      (item) => item.apiId == _tute.apiId,
    );

    if (updated.isNotEmpty) {
      setState(() {
        _tute = updated.first;
      });
    }

    // Return directly to the main Tutes screen after a successful edit.
    if (!mounted) return;
    Navigator.pop(context, {
      'action': 'edited',
      'success': true,
      'message': 'Tute updated successfully.',
    });
  }

  Future<void> _deleteTute() async {
    if (!context.read<SelectedInstituteProvider>().canDeleteModule(
      'Materials',
    )) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete tute?'),
        content: Text(
          'Are you sure you want to delete "${_tute.name}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await context.read<TuteProvider>().deleteTute(materialId: _tute.apiId);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Tute deleted successfully.',
        type: AppMessageType.success,
      );

      if (!mounted) return;
      Navigator.pop(context, {
        'action': 'deleted',
        'success': true,
        'message': 'Tute deleted successfully.',
      });
    } catch (e) {
      if (!mounted) return;

      final errorMessage = e.toString().replaceFirst('Exception: ', '');

      await AppMessageDialog.show(
        context,
        title: 'Unable to Delete Tute',
        message: errorMessage,
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  String _detectFileExtension(Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x25 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x44 &&
        bytes[3] == 0x46) {
      return 'pdf';
    }

    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }

    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }

    throw Exception('Unsupported or unrecognized file format.');
  }

  Future<void> _handleTuteFile({required bool openFile}) async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Materials')) {
      return;
    }

    if (_isFileBusy || !_tute.hasFile) return;

    setState(() {
      _isFileBusy = true;
    });

    try {
      final bytes = await context.read<TuteProvider>().downloadFile(
        materialId: _tute.apiId,
      );

      if (!mounted) return;

      final extension = _detectFileExtension(bytes);
      final fileName =
          '${_tute.name.replaceAll(RegExp(r'[^\w\-]+'), '_')}.$extension';

      if (openFile) {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$fileName');

        await file.writeAsBytes(bytes, flush: true);

        if (!mounted) return;

        await OpenFilex.open(file.path);
      } else {
        debugPrint('========== TUTE DOWNLOAD DEBUG ==========');
        debugPrint('FILE SIZE: ${bytes.length} bytes');
        debugPrint('FILE EXTENSION: $extension');
        debugPrint('FILE NAME: $fileName');

        if (bytes.isEmpty) {
          throw Exception('Downloaded tute file is empty.');
        }

        final savedUri = await FileSaver.instance.saveToDownloads(
          name: fileName.replaceFirst(RegExp(r'\.$extension$'), ''),
          bytes: bytes,
          fileExtension: extension,
          mimeType: extension == 'pdf'
              ? MimeType.pdf
              : extension == 'png'
              ? MimeType.png
              : MimeType.jpeg,
        );

        debugPrint('SAVED TUTE URI: $savedUri');

        if (savedUri == null || savedUri.isEmpty) {
          throw Exception('Unable to save tute to Downloads.');
        }

        if (!mounted) return;

        await AppMessageDialog.show(
          context,
          title: 'Download Successful',
          message: 'Tute downloaded successfully to your Downloads folder.',
          type: AppMessageType.success,
        );
      }
    } catch (e) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Access File',
        message: 'Unable to access tute file: $e',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFileBusy = false;
        });
      }
    }
  }

  void _openBulkDistribution() async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Materials',
    )) {
      return;
    }

    final classProvider = context.read<ClassProvider>();
    final tuteProvider = context.read<TuteProvider>();

    final matchingClasses = classProvider.apiClasses.where(
      (item) => item.id.trim() == _tute.classApiId.trim(),
    );

    if (matchingClasses.isEmpty) {
      AppMessageDialog.show(
        context,
        title: 'Class Not Found',
        message: 'Associated class not found.',
        type: AppMessageType.warning,
      );
      return;
    }

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<TuteProvider>.value(
          value: tuteProvider,
          child: BulkTuteDistributionScreen(
            tute: _tute,
            instituteClass: ClassMapper.fromApi(matchingClasses.first),
          ),
        ),
      ),
    );

    if (!mounted || result == null) return;

    // Return to the Tutes list with the distribution result.
    Navigator.pop(context, result);
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.authHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canEdit = permissions.canEditModule('Materials');
    final canDelete = permissions.canDeleteModule('Materials');
    final canCreate = permissions.canCreateModule('Materials');

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Tute Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: 'Edit tute',
              onPressed: _editTute,
              icon: const Icon(Icons.edit_outlined),
            ),
          if (canDelete)
            IconButton(
              tooltip: 'Delete tute',
              onPressed: _isDeleting ? null : _deleteTute,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
        ],
      ),
      body: Consumer<ClassProvider>(
        builder: (context, classProvider, child) {
          final matchingClasses = classProvider.apiClasses.where(
            (item) => item.id.trim() == _tute.classApiId.trim(),
          );

          final className = matchingClasses.isNotEmpty
              ? matchingClasses.first.name
              : _tute.className;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.menu_book,
                        size: 34,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _tute.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.authHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _tute.status == TuteStatus.active
                            ? 'Active'
                            : 'Archived',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _tute.status == TuteStatus.active
                              ? Colors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Material Information',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _infoRow(
                        'Type',
                        _tute.type == TuteType.tute ? 'Tute' : 'Material',
                      ),
                      _infoRow('Unit number', _tute.unitName),
                      _infoRow('Class', className),
                      _infoRow('Subject', _tute.subjectName),
                      _infoRow('Release date', _formatDate(_tute.releaseDate)),
                      _infoRow('Description', _tute.description ?? ''),
                      _infoRow(
                        'Digital copy',
                        _tute.hasFile ? 'Available' : 'Not uploaded',
                      ),

                      if (_tute.hasFile) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // Expanded(
                            //   child: OutlinedButton.icon(
                            //     onPressed: _isFileBusy
                            //         ? null
                            //         : () => _handleTuteFile(openFile: true),
                            //     icon: const Icon(
                            //       Icons.visibility_outlined,
                            //       size: 18,
                            //     ),
                            //     label: const Text('View file'),
                            //   ),
                            // ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isFileBusy
                                    ? null
                                    : () => _handleTuteFile(openFile: false),
                                icon: const Icon(
                                  Icons.download_outlined,
                                  size: 18,
                                ),
                                label: const Text('Download'),
                              ),
                            ),
                          ],
                        ),
                        if (_isFileBusy)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Distribution Summary',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authHeading,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _countItem('Eligible', _tute.eligible),
                          _countItem('Received', _tute.received),
                          _countItem('Pending', _tute.pending),
                        ],
                      ),
                    ],
                  ),
                ),

                if (canCreate) ...[
                  const SizedBox(height: 22),

                  PrimaryButton(
                    text: 'Bulk Distribute',
                    icon: Icons.groups_outlined,
                    onPressed: _isDeleting ? null : _openBulkDistribution,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _countItem(String label, int count) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),
        ],
      ),
    );
  }
}
