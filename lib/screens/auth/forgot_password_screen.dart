import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialUsername;

  const ForgotPasswordScreen({super.key, this.initialUsername});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _codeSent = false;
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  String? _expiresAt;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();

    _usernameController.text = widget.initialUsername ?? '';
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _usernameController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCountdown(int seconds) {
    _resendTimer?.cancel();

    setState(() {
      _resendSeconds = seconds;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          _resendSeconds = 0;
        });
      } else {
        setState(() {
          _resendSeconds--;
        });
      }
    });
  }

  Future<void> _sendCode() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _authService.forgotPassword(
        username: _usernameController.text.trim(),
      );

      if (!mounted) return;

      final resendSeconds =
          int.tryParse(result['resendAfterSeconds'].toString()) ?? 60;

      setState(() {
        _codeSent = true;
        _expiresAt = result['expiresAt']?.toString();
      });

      _startResendCountdown(resendSeconds);

      await AppMessageDialog.show(
        context,
        title: 'Verification Code Sent',
        message: result['message']?.toString() ?? 'A verification code has been sent to your registered email and mobile number.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Send Code',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final message = await _authService.resetPassword(
        username: _usernameController.text.trim(),
        code: _codeController.text.trim(),
        newPassword: _newPasswordController.text,
      );

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Password Reset Successful',
        message: message,
        type: AppMessageType.success,
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Password Reset Failed',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      maxLength: maxLength,
      style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.authHint),
        prefixIcon: Icon(icon, size: 19, color: AppColors.authIcon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.authFieldBackground,
        isDense: true,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.authFieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      appBar: AppBar(
        backgroundColor: AppColors.authBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: Text(
          _codeSent ? 'Reset password' : 'Forgot password',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 45),
                Icon(
                  _codeSent ? Icons.lock_reset_outlined : Icons.lock_outline,
                  size: 55,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  _codeSent ? 'Create a new password' : 'Forgot your password?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _codeSent
                      ? 'Enter the 6-digit verification code sent to your registered email and mobile number.'
                      : 'Enter your username or NIC. We will send a verification code to your registered email and mobile number.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                _buildTextField(
                  controller: _usernameController,
                  hint: 'Username or NIC',
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your username or NIC';
                    }
                    return null;
                  },
                ),

                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _codeController,
                    hint: '6-digit verification code',
                    icon: Icons.verified_user_outlined,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    validator: (value) {
                      if (value == null || value.trim().length != 6) {
                        return 'Enter the 6-digit verification code';
                      }
                      return null;
                    },
                  ),
                  if (_expiresAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Code expires: $_expiresAt',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.authIcon,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _newPasswordController,
                    hint: 'New password',
                    icon: Icons.lock_outline,
                    obscureText: !_showPassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                      icon: Icon(
                        _showPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter a new password';
                      }
                      if (value.length < 8) {
                        return 'Use at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _confirmPasswordController,
                    hint: 'Confirm new password',
                    icon: Icons.lock_outline,
                    obscureText: !_showConfirmPassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _showConfirmPassword = !_showConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _showConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Confirm your new password';
                      }
                      if (value != _newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 22),

                PrimaryButton(
                  text: _codeSent ? 'Reset password' : 'Send verification code',
                  isLoading: _isLoading,
                  onPressed: _codeSent ? _resetPassword : _sendCode,
                ),

                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _resendSeconds == 0 && !_isLoading
                        ? _sendCode
                        : null,
                    child: Text(
                      _resendSeconds > 0
                          ? 'Resend code in $_resendSeconds seconds'
                          : 'Resend verification code',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
