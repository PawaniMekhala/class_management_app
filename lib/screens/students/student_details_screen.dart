import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:file_saver/file_saver.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/student_detail_model.dart';
import '../../models/student_model.dart';
import '../../models/enrollment_model.dart';
import '../../providers/student_detail_provider.dart';
import '../../widgets/cards/student_enrolled_class_tile.dart';
import '../../widgets/cards/student_qr_card.dart';
import '../../providers/enrollment_provider.dart';
import '../enrollment/enroll_student_screen.dart';
import 'edit_student_profile_screen.dart';
import '../../widgets/dialogs/manage_student_status_dialog.dart';
import '../enrollment/enrollment_details_screen.dart';

class StudentDetailsScreen extends StatelessWidget {
  final StudentModel student;
  final int instituteId;

  const StudentDetailsScreen({
    super.key,
    required this.student,
    required this.instituteId,
  });

  @override
  Widget build(BuildContext context) {
    final studentUuid = student.studentId;

    if (studentUuid == null || studentUuid.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Student ID is unavailable.')),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => StudentDetailProvider()
            ..loadStudent(
              instituteId: instituteId,
              localId: student.id,
              studentId: studentUuid,
            ),
        ),
        ChangeNotifierProvider(
          create: (_) => EnrollmentProvider()
            ..loadStudentEnrollments(
              instituteId: instituteId,
              studentId: studentUuid,
            ),
        ),
      ],
      child: const _StudentDetailsView(),
    );
  }
}

class _StudentDetailsView extends StatefulWidget {
  const _StudentDetailsView();

  @override
  State<_StudentDetailsView> createState() => _StudentDetailsViewState();
}

class _StudentDetailsViewState extends State<_StudentDetailsView> {
  final ScreenshotController _screenshotController = ScreenshotController();

  bool _isSharing = false;

  Future<void> _openManageStatus(StudentDetailModel student) async {
    if (!context.read<SelectedInstituteProvider>().canEditModule('Students') ||
        !student.canEditProfile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to manage this student.'),
        ),
      );
      return;
    }

    final message = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ManageStudentStatusDialog(student: student),
    );

    if (!mounted || message == null) return;

    await context.read<StudentDetailProvider>().loadStudent(
      instituteId: student.instituteId,
      localId: student.id,
      studentId: student.studentUuid,
    );

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Status Updated Successfully'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditStudent(StudentDetailModel student) async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();

    if (!selectedInstituteProvider.canEditModule('Students') ||
        !student.canEditProfile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to edit this student.'),
        ),
      );
      return;
    }

    final wasUpdated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<SelectedInstituteProvider>.value(
          value: selectedInstituteProvider,
          child: EditStudentProfileScreen(student: student),
        ),
      ),
    );

    if (!mounted || wasUpdated != true) return;

    await context.read<StudentDetailProvider>().loadStudent(
      instituteId: student.instituteId,
      localId: student.id,
      studentId: student.studentUuid,
    );
  }

  Future<void> _showQrDownloadDialog({
    required bool isSuccess,
    required String message,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Column(
            children: [
              Icon(
                isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                color: isSuccess ? const Color(0xFF2EAD67) : Colors.red,
                size: 55,
              ),
              const SizedBox(height: 12),
              Text(
                isSuccess ? 'Download Successful' : 'Download Failed',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.authHeading,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.authIcon),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: 120,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openEnrollmentDetails(EnrollmentModel enrollment) async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();

    if (!selectedInstituteProvider.canViewModule('Enrollment')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You do not have permission to view enrollment details.',
          ),
        ),
      );
      return;
    }

    final enrollmentProvider = context.read<EnrollmentProvider>();

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<EnrollmentProvider>.value(
              value: enrollmentProvider,
            ),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedInstituteProvider,
            ),
          ],
          child: EnrollmentDetailsScreen(enrollmentId: enrollment.id),
        ),
      ),
    );
  }

  Future<void> _openClassEnrollment(StudentDetailModel student) async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();

    if (!selectedInstituteProvider.canCreateModule('Enrollment')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to enroll students.'),
        ),
      );
      return;
    }

    final enrollmentProvider = EnrollmentProvider();

    try {
      final enrolled = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MultiProvider(
            providers: [
              ChangeNotifierProvider<EnrollmentProvider>.value(
                value: enrollmentProvider,
              ),
              ChangeNotifierProvider<SelectedInstituteProvider>.value(
                value: selectedInstituteProvider,
              ),
            ],
            child: EnrollStudentScreen(
              instituteId: student.instituteId,
              studentId: student.id,
            ),
          ),
        ),
      );

      if (!mounted) return;

      if (enrolled == true) {
        await context.read<StudentDetailProvider>().loadStudent(
          instituteId: student.instituteId,
          localId: student.id,
          studentId: student.studentUuid,
        );
        if (!mounted) return;

        await context.read<EnrollmentProvider>().loadStudentEnrollments(
          instituteId: student.instituteId,
          studentId: student.studentUuid,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student enrolled successfully.')),
        );
      }
    } finally {
      enrollmentProvider.dispose();
    }
  }

  //   Future<void> _downloadQrCard(StudentDetailModel student) async {
  //     if (_isSharing) return;

  //     if (student.qrValue.trim().isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('QR code is not available.')),
  //       );
  //       return;
  //     }

  //     setState(() => _isSharing = true);

  //     try {
  //       // Generate a QR image
  //       // final qrPainter = QrPainter(
  //       //   data: student.qrValue,
  //       //   version: QrVersions.auto,
  //       //   errorCorrectionLevel: QrErrorCorrectLevel.M,
  //       //   // color: Colors.black,
  //       //   // emptyColor: Colors.white,
  //       //   eyeStyle: const QrEyeStyle(
  //       //     eyeShape: QrEyeShape.square,
  //       //     color: Colors.black,
  //       //   ),
  //       //   dataModuleStyle: const QrDataModuleStyle(
  //       //     dataModuleShape: QrDataModuleShape.square,
  //       //     color: Colors.black,
  //       //   ),
  //       // );

  // // Capture the complete StudentQrCard widget.
  // final Uint8List? capturedImage =
  //     await _screenshotController.capture(
  //   pixelRatio: 3.0,
  // );

  // if (capturedImage == null) {
  //   throw Exception('Failed to capture student QR card.');
  // }

  // final Uint8List bytes = capturedImage;

  //       // Create a high-resolution QR PNG with a white border.
  //       // final ui.Image qrImage = await qrPainter.toImage(1024);

  //       // final byteData = await qrImage.toByteData(format: ui.ImageByteFormat.png);

  //       // qrImage.dispose();

  //       // if (byteData == null) {
  //       //   throw Exception('Failed to generate QR image.');
  //       // }

  //       // final Uint8List bytes = byteData.buffer.asUint8List();

  //       // Create a safe file name.
  //       final safeCode = student.studentCode.replaceAll(
  //         RegExp(r'[^a-zA-Z0-9_-]'),
  //         '_',
  //       );

  //       // Download only the QR code.
  //       // await FileSaver.instance.saveFile(
  //       //   name: 'student_qr_$safeCode',
  //       //   bytes: bytes,
  //       //   fileExtension: 'png',
  //       //   mimeType: MimeType.png,
  //       // );
  //       final savedUri = await FileSaver.instance.saveToDownloads(
  //         name: 'student_qr_$safeCode',
  //         bytes: bytes,
  //         fileExtension: 'png',
  //         mimeType: MimeType.png,
  //       );

  //       if (savedUri == null || savedUri.isEmpty) {
  //         throw Exception('Failed to save QR code to Downloads.');
  //       }

  //       if (!mounted) return;

  //       await _showQrDownloadDialog(
  //         isSuccess: true,
  //         message: 'Student QR code saved successfully in your Downloads folder.',
  //       );
  //     } catch (e, stackTrace) {
  //       debugPrint('QR download error: $e');
  //       debugPrintStack(stackTrace: stackTrace);

  //       if (!mounted) return;

  //       await _showQrDownloadDialog(
  //         isSuccess: false,
  //         message: 'Unable to download the QR code. Please try again.',
  //       );
  //     } finally {
  //       if (mounted) {
  //         setState(() => _isSharing = false);
  //       }
  //     }
  //   }

  Future<void> _downloadQrCard(StudentDetailModel student) async {
    if (_isSharing) return;

    if (student.qrValue.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR code is not available.')),
      );
      return;
    }

    setState(() => _isSharing = true);

    try {
      // Generate QR code with black modules.
      final qrPainter = QrPainter(
        data: student.qrValue,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
      );

      // Generate high-resolution QR.
      final ui.Image qrImage = await qrPainter.toImage(900);

      final byteData = await qrImage.toByteData(format: ui.ImageByteFormat.png);

      qrImage.dispose();

      if (byteData == null) {
        throw Exception('Failed to generate QR image.');
      }

      // Original QR image.
      final Uint8List qrBytes = byteData.buffer.asUint8List();

      // Add a white border around the QR image.
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      const double padding = 100;
      const double qrSize = 900;
      const double totalSize = qrSize + (padding * 2);

      final backgroundPaint = Paint()..color = Colors.white;

      final borderPaint = Paint()
        ..color = const Color(0xFFE5EAF0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;

      final rect = Rect.fromLTWH(0, 0, totalSize, totalSize);

      final cardRect = RRect.fromRectAndRadius(rect, const Radius.circular(45));

      canvas.drawRRect(cardRect, backgroundPaint);
      canvas.drawRRect(cardRect, borderPaint);

      final codec = await ui.instantiateImageCodec(qrBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      canvas.drawImage(image, const Offset(padding, padding), Paint());

      image.dispose();
      codec.dispose();

      final picture = recorder.endRecording();
      final finalImage = await picture.toImage(
        totalSize.toInt(),
        totalSize.toInt(),
      );

      final finalData = await finalImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      finalImage.dispose();

      if (finalData == null) {
        throw Exception('Failed to create bordered QR image.');
      }

      final Uint8List bytes = finalData.buffer.asUint8List();

      final safeCode = student.studentCode.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '_',
      );

      final savedUri = await FileSaver.instance.saveToDownloads(
        name: 'student_qr_$safeCode',
        bytes: bytes,
        fileExtension: 'png',
        mimeType: MimeType.png,
      );

      if (savedUri == null || savedUri.isEmpty) {
        throw Exception('Failed to save QR code.');
      }

      if (!mounted) return;

      await _showQrDownloadDialog(
        isSuccess: true,
        message: 'Student QR code saved successfully in your Downloads folder.',
      );
    } catch (e, stackTrace) {
      debugPrint('QR download error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      await _showQrDownloadDialog(
        isSuccess: false,
        message: 'Unable to download the QR code. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Icon(icon, size: 19, color: AppColors.primary),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.authHeading,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.authIcon,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.authHeading,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _guardianCard(StudentGuardianModel guardian) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guardian.name,
            style: const TextStyle(
              color: AppColors.authHeading,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            [
              guardian.relationship,
              guardian.mobile,
              if (guardian.isPrimary) 'Primary contact',
              if (guardian.isEmergency) 'Emergency',
            ].join(' · '),
            style: const TextStyle(color: AppColors.authIcon, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _studentContent(
    StudentDetailModel student, {
    required bool canCreateEnrollment,
  }) {
    final enrollmentProvider = context.watch<EnrollmentProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _showLargeQrCode(student),
            child: Screenshot(
              controller: _screenshotController,
              child: StudentQrCard(student: student),
            ),
          ),

          const SizedBox(height: 2),

          // DOWNLOAD QR CARD
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            child: TextButton.icon(
              onPressed: _isSharing ? null : () => _downloadQrCard(student),
              icon: _isSharing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined, size: 16),
              label: const Text(
                'Download QR card',
                style: TextStyle(fontSize: 11),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ),

          const SizedBox(height: 10),

          // PERSONAL DETAILS
          _detailRow(
            icon: Icons.badge_outlined,
            label: 'Username',
            value: student.username,
          ),

          _detailRow(
            icon: Icons.cake_outlined,
            label: 'Date of birth',
            value: student.dateOfBirth,
          ),

          _detailRow(icon: Icons.wc, label: 'Gender', value: student.gender),

          _detailRow(
            icon: Icons.school_outlined,
            label: 'School',
            value: student.school,
          ),

          _detailRow(
            icon: Icons.phone_android,
            label: 'Mobile',
            value: student.mobile,
          ),

          _detailRow(
            icon: Icons.message_outlined,
            label: 'WhatsApp',
            value: student.whatsapp,
          ),

          _detailRow(
            icon: Icons.home_work_outlined,
            label: 'Address',
            value: student.address,
          ),

          _detailRow(
            icon: Icons.event_outlined,
            label: 'Admission',
            value:
                '${DateFormat('MMM d, yyyy').format(student.instituteRegistration.admissionDate)}'
                ' · registration fee '
                '${student.instituteRegistration.currency} '
                '${student.instituteRegistration.registrationFeePaid.toStringAsFixed(2)}',
          ),

          // PARENTS / GUARDIANS
          _sectionTitle('Parents / guardians'),

          ...student.guardians.map(
            (guardian) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _guardianCard(guardian),
            ),
          ),

          const SizedBox(height: 4),

          // ENROLLED CLASSES
          Row(
            children: [
              Expanded(
                child: Text(
                  'Classes (${enrollmentProvider.studentEnrollments.length})',
                  style: const TextStyle(
                    color: AppColors.authHeading,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openClassEnrollment(student),
                icon: const Icon(Icons.person_add_alt_1, size: 16),
                label: const Text('Enroll', style: TextStyle(fontSize: 11)),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ],
          ),

          if (enrollmentProvider.isStudentEnrollmentsLoading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (enrollmentProvider.studentEnrollmentsError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    enrollmentProvider.studentEnrollmentsError!,
                    style: const TextStyle(fontSize: 11, color: Colors.red),
                  ),
                  TextButton(
                    onPressed: () {
                      enrollmentProvider.loadStudentEnrollments(
                        instituteId: student.instituteId,
                        studentId: student.studentUuid,
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (enrollmentProvider.studentEnrollments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'This student is not enrolled in any classes.',
                style: TextStyle(fontSize: 11, color: AppColors.authIcon),
              ),
            )
          else
            ...enrollmentProvider.studentEnrollments.map(
              (enrollment) => StudentEnrolledClassTile.fromEnrollment(
                enrollment: enrollment,
                onTap: () => _openEnrollmentDetails(enrollment),
              ),
            ),
        ],
      ),
    );
  }

  void _showLargeQrCode(StudentDetailModel student) {
    if (student.qrValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR code is not available for this student.'),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  student.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(student.studentCode, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final qrSize = (MediaQuery.sizeOf(context).width - 100)
                        .clamp(160.0, 300.0);

                    return QrImageView(
                      data: student.qrValue,
                      version: QrVersions.auto,
                      size: qrSize,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(12),
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Present this QR code for scanning',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewStudents = permissions.canViewModule('Students');
    final canEditStudents = permissions.canEditModule('Students');
    final canCreateEnrollment = permissions.canCreateModule('Enrollment');

    return Consumer<StudentDetailProvider>(
      builder: (context, provider, child) {
        final student = provider.student;

        return Scaffold(
          backgroundColor: AppColors.profileBackground,

          appBar: AppBar(
            backgroundColor: AppColors.profileBackground,
            foregroundColor: AppColors.authHeading,
            elevation: 0,

            titleSpacing: 0,

            title: Text(
              student?.name ?? 'Student Details',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),

            actions: [
              // ADMIN: EDIT STUDENT

              if (canEditStudents && student != null && student.canEditProfile)
                IconButton(
                  tooltip: 'Edit student',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _openEditStudent(student),
                ),

              // ADMIN: MORE OPTIONS
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'Manage status') {
                    if (student != null) {
                      _openManageStatus(student);
                    }
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$value action will be added later.'),
                    ),
                  );
                },
                itemBuilder: (_) => const [
                  // PopupMenuItem(
                  //   value: 'View history',
                  //   child: Text('View history'),
                  // ),
                  PopupMenuItem(
                    value: 'Manage status',
                    child: Text('Manage status'),
                  ),
                ],
              ),
            ],
          ),

          body: !canViewStudents
              ? const Center(
                  child: Text('You do not have permission to view students.'),
                )
              : provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.errorMessage != null
              ? Center(child: Text(provider.errorMessage!))
              : student == null
              ? const Center(child: Text('Student not found'))
              : _studentContent(
                  student,
                  canCreateEnrollment: canCreateEnrollment,
                ),
        );
      },
    );
  }
}
