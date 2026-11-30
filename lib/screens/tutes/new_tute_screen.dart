import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../providers/class_provider.dart';
import '../../providers/tute_provider.dart';
import '../../models/tute_model.dart';
import '../../core/theme/app_colors.dart';

import 'dart:typed_data';

class NewTuteScreen extends StatefulWidget {
  final TuteModel? tute;

  const NewTuteScreen({super.key, this.tute});

  bool get isEditing => tute != null;

  @override
  State<NewTuteScreen> createState() => _NewTuteScreenState();
}

class _NewTuteScreenState extends State<NewTuteScreen> {
  final _titleController = TextEditingController();
  final _unitController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedType = 'Tute';
  String? _selectedClass;
  bool _isActive = true;

  PlatformFile? _selectedFile;
  int? _selectedFileSize;

  bool _isSaving = false;

  DateTime _releaseDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    debugPrint('========== NEW TUTE SCREEN OPENED ==========');
    debugPrint('Received tute: ${widget.tute}');
    debugPrint('Received tute title: ${widget.tute?.name}');
    debugPrint('Received tute API ID: ${widget.tute?.apiId}');
    debugPrint('Is editing: ${widget.isEditing}');

    _populateForm();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClassProvider>().loadApiClasses();
    });
  }

  void _populateForm() {
    final tute = widget.tute;
    if (tute == null) return;

    _titleController.text = tute.name;
    _unitController.text = tute.unitName;
    _descriptionController.text = tute.description ?? '';

    _selectedType = tute.type == TuteType.tute ? 'Tute' : 'Material';
    _selectedClass = tute.classApiId;
    _isActive = tute.status == TuteStatus.active;
    _releaseDate = tute.releaseDate;
  }

  Future<void> _pickAttachment() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (file == null) return;

      final fileBytes = await file.readAsBytes();

      if (fileBytes.isEmpty) {
        if (!mounted) return;
        await AppMessageDialog.show(
          context,
          title: 'File Error',
          message: 'Unable to read the selected file. Please try again.',
          type: AppMessageType.error,
        );
        return;
      }

      const maxFileSize = 25 * 1024 * 1024;

      if (fileBytes.length > maxFileSize) {
        if (!mounted) return;
        await AppMessageDialog.show(
          context,
          title: 'File Too Large',
          message: 'File size must not exceed 25 MB.',
          type: AppMessageType.warning,
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _selectedFile = file;
        _selectedFileSize = fileBytes.length;
      });
    } catch (e) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'File Selection Failed',
        message: e.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectReleaseDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _releaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        _releaseDate = selectedDate;
      });
    }
  }

  Future<void> _saveTute() async {
    if (_isSaving) return;

    if (_titleController.text.trim().isEmpty ||
        _selectedClass == null ||
        _unitController.text.trim().isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Missing Information',
        message: 'Please fill in all required fields.',
        type: AppMessageType.warning,
      );
      return;
    }

    final existingTute = widget.tute;

    if (existingTute != null && existingTute.apiId.isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Invalid Tute',
        message: 'Invalid tute ID.',
        type: AppMessageType.error,
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final tuteProvider = context.read<TuteProvider>();

      Uint8List? fileBytes;

      if (_selectedFile != null) {
        fileBytes = await _selectedFile!.readAsBytes();

        if (fileBytes.isEmpty) {
          throw Exception(
            'The selected file is empty. Please select it again.',
          );
        }
      }

      if (existingTute == null) {
        await tuteProvider.createTute(
          instituteId: 1,
          classId: 0,
          classApiId: _selectedClass!,
          name: _titleController.text.trim(),
          unitName: _unitController.text.trim(),
          releaseDate: _releaseDate,
          status: _isActive ? TuteStatus.active : TuteStatus.archived,
          type: _selectedType == 'Tute' ? TuteType.tute : TuteType.material,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

        if (_selectedFile != null && fileBytes != null) {
          if (tuteProvider.tutes.isEmpty) {
            throw Exception('Created material could not be retrieved.');
          }

          final createdTute = tuteProvider.tutes.first;

          if (createdTute.apiId.isEmpty) {
            throw Exception('Created material has an invalid ID.');
          }

          await tuteProvider.uploadFile(
            materialId: createdTute.apiId,
            fileBytes: fileBytes,
            fileName: _selectedFile!.name,
          );
        }
      } else {
        await tuteProvider.updateTute(
          materialId: existingTute.apiId,
          instituteId: 1,
          classApiId: _selectedClass!,
          name: _titleController.text.trim(),
          unitName: _unitController.text.trim(),
          releaseDate: _releaseDate,
          status: _isActive ? TuteStatus.active : TuteStatus.archived,
          type: _selectedType == 'Tute' ? TuteType.tute : TuteType.material,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

        if (_selectedFile != null && fileBytes != null) {
          await tuteProvider.uploadFile(
            materialId: existingTute.apiId,
            fileBytes: fileBytes,
            fileName: _selectedFile!.name,
          );
        }
      }

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: existingTute == null ? 'Success' : 'Tute Updated',
        message: existingTute == null
            ? 'Tute created successfully!'
            : 'Tute updated successfully!',
        type: AppMessageType.success,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Failed to save tute: $e');

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: existingTute == null ? 'Creation Failed' : 'Update Failed',
        message: e.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.authHint),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.profileDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Widget _buildStatusButton(String title, bool active) {
    final selected = _isActive == active;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _isActive = active;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.authIcon,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Digital Copy (Optional)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _pickAttachment,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  _selectedFile == null
                      ? Icons.cloud_upload_outlined
                      : Icons.insert_drive_file_outlined,
                  size: 35,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  _selectedFile == null
                      ? 'Tap to attach a file'
                      : _selectedFile!.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 5),
                Text(
                  _selectedFile == null
                      ? 'PDF, JPG or PNG (Max 25 MB)'
                      : '${((_selectedFileSize ?? 0) / (1024 * 1024)).toStringAsFixed(2)} MB',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        if (_selectedFile != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _selectedFile = null;
                  _selectedFileSize = null;
                });
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove file'),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('========== NEW TUTE APPBAR ==========');
    debugPrint('Tute is null: ${widget.tute == null}');
    debugPrint('isEditing: ${widget.isEditing}');

    return Scaffold(
      backgroundColor: AppColors.profileBackground,

      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: Text(
          widget.isEditing ? 'Edit Tute' : 'New Tute',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: _inputDecoration('Title'),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: _inputDecoration('Type'),
                    items: const [
                      DropdownMenuItem(value: 'Tute', child: Text('Tute')),
                      DropdownMenuItem(
                        value: 'Material',
                        child: Text('Material'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedType = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _unitController,
                    decoration: _inputDecoration('Unit no.'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Classes are loaded from the backend API.
            Consumer<ClassProvider>(
              builder: (context, classProvider, child) {
                final classes = classProvider.apiClasses
                    .where((item) => item.status == 'Active')
                    .toList();

                return DropdownButtonFormField<String>(
                  initialValue: _selectedClass,
                  isExpanded: true,
                  decoration: _inputDecoration('Class'),
                  items: classes.map((classItem) {
                    return DropdownMenuItem<String>(
                      value: classItem.id,
                      child: Text(
                        '${classItem.classCode} - ${classItem.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClass = value;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: _selectReleaseDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_available, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Release on ${_releaseDate.day}/${_releaseDate.month}/${_releaseDate.year}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.authHeading,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Not handed out before this date',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.authIcon,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: _inputDecoration('Description (optional)'),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.profileDivider),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _buildStatusButton('✓  Active', true),
                  _buildStatusButton('Archived', false),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _buildAttachmentSection(),
            const SizedBox(height: 16),

            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveTute,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save tute',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
