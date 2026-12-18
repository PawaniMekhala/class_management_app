import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/custom_text_field.dart';

class SignInForm extends StatefulWidget {
  final TextEditingController usernameController;
  final TextEditingController passwordController;

  final String usernameHint;
  final String? usernameLabel;
  final IconData usernameIcon;
  final TextInputType usernameKeyboardType;

  final String passwordHint;
  final String? passwordLabel;
  final IconData passwordIcon;

  final bool showPasswordVisibilityToggle;
  final bool showFieldLabels;

  final bool isLoading;
  final VoidCallback onSignIn;
  final VoidCallback onForgotPassword;

  final String signInButtonText;
  final IconData? signInButtonIcon;

  const SignInForm({
    super.key,
    required this.usernameController,
    required this.passwordController,
    required this.onSignIn,
    required this.onForgotPassword,
    this.usernameHint = 'Username or NIC',
    this.usernameLabel,
    this.usernameIcon = Icons.person_outline,
    this.usernameKeyboardType = TextInputType.text,
    this.passwordHint = 'Password',
    this.passwordLabel,
    this.passwordIcon = Icons.lock_outline,
    this.showPasswordVisibilityToggle = true,
    this.showFieldLabels = false,
    this.isLoading = false,
    this.signInButtonText = 'Sign in',
    this.signInButtonIcon,
  });

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showFieldLabels && widget.usernameLabel != null) ...[
          Text(
            widget.usernameLabel!,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
        ],

        CustomTextField(
          hint: widget.usernameHint,
          icon: widget.usernameIcon,
          controller: widget.usernameController,
          keyboardType: widget.usernameKeyboardType,
        ),

        const SizedBox(height: 16),

        if (widget.showFieldLabels && widget.passwordLabel != null) ...[
          Text(
            widget.passwordLabel!,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
        ],

        TextField(
          controller: widget.passwordController,
          obscureText: widget.showPasswordVisibilityToggle
              ? _obscurePassword
              : true,
          decoration: InputDecoration(
            hintText: widget.passwordHint,
            prefixIcon: Icon(widget.passwordIcon),
            suffixIcon: widget.showPasswordVisibilityToggle
                ? IconButton(
                    tooltip: _obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  )
                : null,
          ),
        ),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: widget.onForgotPassword,
            child: const Text(
              'Forgot Password?',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        PrimaryButton(
          text: widget.signInButtonText,
          icon: widget.signInButtonIcon,
          isLoading: widget.isLoading,
          onPressed: widget.onSignIn,
        ),
      ],
    );
  }
}
