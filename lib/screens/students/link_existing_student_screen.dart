import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/buttons/primary_button.dart';

class LinkExistingStudentScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const LinkExistingStudentScreen({super.key, required this.student});

  @override
  State<LinkExistingStudentScreen> createState() =>
      _LinkExistingStudentScreenState();
}

class _LinkExistingStudentScreenState extends State<LinkExistingStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _codeController = TextEditingController();
  final _feeController = TextEditingController();

  DateTime _admissionDate = DateTime.now();

  // Temporary UI state.
  // Later this will come from Student/RequestLink.
  bool _requestCompleted = false;
  bool _consentRequired = true;

  String get _studentName =>
      widget.student['fullName']?.toString() ??
      widget.student['name']?.toString() ??
      'Unknown student';

  String get _studentNumber =>
      widget.student['number']?.toString() ??
      widget.student['student_code']?.toString() ??
      '-';

  String get _studentDetail => widget.student['detail']?.toString() ?? '-';

  String get _maskedMobile => widget.student['maskedMobile']?.toString() ?? '-';

  bool get _alreadyInInstitute => widget.student['inThisInstitute'] == true;

  @override
  void dispose() {
    _codeController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _selectAdmissionDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _admissionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected != null && mounted) {
      setState(() => _admissionDate = selected);
    }
  }

  void _requestLink() {
    if (_alreadyInInstitute) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This student is already registered at this institute.',
          ),
        ),
      );
      return;
    }

    // TO DO: Integrate POST Student/RequestLink.
    // For now, this only reveals the next UI step.
    setState(() {
      _requestCompleted = true;
      _consentRequired = true;
    });
  }

  void _completeLink() {
    if (!_formKey.currentState!.validate()) return;

    // TO DO: Integrate POST Student/Link.
    // Do not show a success message until the API confirms success.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Link form is ready. Backend integration is the next step.',
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: const Text(
          'Link Existing Student',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Student Information',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _infoRow('Name', _studentName),
                  _infoRow('Student No.', _studentNumber),
                  _infoRow('Grade', _studentDetail),
                  _infoRow('Mobile', _maskedMobile),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (_alreadyInInstitute)
              const Text(
                'This student is already registered at this institute.',
                style: TextStyle(fontSize: 12, color: AppColors.authHeading),
              )
            else if (!_requestCompleted) ...[
              const Text(
                'Request permission to link this student '
                'to the selected institute.',
                style: TextStyle(fontSize: 12, color: AppColors.authHeading),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                text: 'Request Link',
                icon: Icons.link,
                onPressed: _requestLink,
              ),
            ] else ...[
              const Text(
                'Complete Student Linking',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.authHeading,
                ),
              ),

              const SizedBox(height: 14),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_consentRequired) ...[
                      TextFormField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Consent code',
                          hintText: 'Enter verification code',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (_consentRequired &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter the consent code';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],

                    InkWell(
                      onTap: _selectAdmissionDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Admission date',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          DateFormat('dd MMM yyyy').format(_admissionDate),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _feeController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Registration fee (optional)',
                        prefixText: 'LKR ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }

                        final fee = double.tryParse(value.trim());

                        if (fee == null || fee < 0) {
                          return 'Enter a valid registration fee';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    PrimaryButton(
                      text: 'Link Student',
                      icon: Icons.check_circle_outline,
                      onPressed: _completeLink,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
