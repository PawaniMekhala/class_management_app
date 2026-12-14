import 'package:flutter/material.dart';

import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
// import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_saver/file_saver.dart';

import '../contact_us_screen.dart';

// import '../../providers/theme_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/custom_text_field.dart';
import 'select_institute_screen.dart';
import 'register_institute_screen.dart';
import 'forgot_password_screen.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/token_storage_service.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  final TokenStorageService _tokenStorageService = TokenStorageService();

  // final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // bool _googleSignInInitialized = false;

  bool _obscurePassword = true;
  bool _isLoggingIn = false;
  bool _isDownloadingGuide = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _openExternalLink(String url) async {
    final uri = Uri.parse(url);

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && mounted) {
        await _showMessage(
          'Unable to open this link. Please try again.',
          title: 'Unable to Open',
          type: AppMessageType.error,
        );
      }
    } catch (error) {
      if (!mounted) return;

      await _showMessage(
        'Unable to open this link.',
        title: 'Error',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _openWhatsApp() async {
    await _openExternalLink('https://wa.me/94716690690');
  }

  Future<void> _callSupport() async {
    await _openExternalLink('tel:+94716690690');
  }

  Future<void> _sendSMS() async {
    await _openExternalLink('sms:+94716690690');
  }

  Future<void> _openWebsite() async {
    await _openExternalLink('https://www.theclass.lk');
  }

  void _openContactUs() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactUsScreen()),
    );
  }

  // Future<void> _downloadUserGuide() async {
  //   if (_isDownloadingGuide) return;

  //   setState(() {
  //     _isDownloadingGuide = true;
  //   });

  //   try {
  //     // Read the PDF from Flutter assets.
  //     final data = await rootBundle.load('assets/docs/user_guide.pdf');

  //     final bytes = data.buffer.asUint8List();

  //     // Save the PDF to the device.
  //     await FileSaver.instance.saveFile(
  //       name: 'The_Class_User_Guide',
  //       bytes: bytes,
  //       fileExtension: 'pdf',
  //       mimeType: MimeType.pdf,
  //     );

  //     if (!mounted) return;

  //     await _showMessage(
  //       'The User Guide has been saved successfully.',
  //       title: 'Download Complete',
  //       type: AppMessageType.success,
  //     );
  //   } catch (error) {
  //     debugPrint('USER GUIDE DOWNLOAD ERROR: $error');

  //     if (!mounted) return;

  //     await _showMessage(
  //       'Unable to download the User Guide. Please try again.',
  //       title: 'Download Failed',
  //       type: AppMessageType.error,
  //     );
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isDownloadingGuide = false;
  //       });
  //     }
  //   }
  // }

  Future<void> _downloadUserGuide() async {
    if (_isDownloadingGuide) return;

    setState(() {
      _isDownloadingGuide = true;
    });

    try {
      // Request storage permission on Android 9 and below.
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;

        if (androidInfo.version.sdkInt <= 28) {
          final permission = await Permission.storage.request();

          if (!permission.isGranted) {
            if (!mounted) return;

            await _showMessage(
              'Storage permission is required to download the User Guide. '
              'Please grant storage permission in your app settings.',
              title: 'Permission Required',
              type: AppMessageType.error,
            );

            return;
          }
        }
      }

      // Load PDF from Flutter assets.
      final data = await rootBundle.load('assets/docs/user_guide.pdf');

      final bytes = data.buffer.asUint8List();

      debugPrint('USER GUIDE SIZE: ${bytes.length}');
      debugPrint('PDF HEADER: ${String.fromCharCodes(bytes.take(5))}');

      if (bytes.isEmpty) {
        throw Exception('The User Guide PDF is empty.');
      }

      // Save PDF to Android Downloads folder.
      final savedUri = await FileSaver.instance.saveToDownloads(
        name: 'The_Class_User_Guide',
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );

      if (savedUri == null || savedUri.isEmpty) {
        throw Exception('Unable to save PDF to Downloads.');
      }

      if (!mounted) return;

      await _showMessage(
        'The User Guide has been saved successfully in your Downloads folder.',
        title: 'Download Complete',
        type: AppMessageType.success,
      );
    } catch (error, stackTrace) {
      debugPrint('USER GUIDE DOWNLOAD ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      await _showMessage(
        'Unable to download the User Guide. Please try again.',
        title: 'Download Failed',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingGuide = false;
        });
      }
    }
  }

  Widget _buildSupportAction({
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 66,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showMessage(
    String message, {
    AppMessageType type = AppMessageType.info,
    String title = 'Information',
  }) async {
    await AppMessageDialog.show(
      context,
      title: title,
      message: message,
      type: type,
    );
  }

  Future<void> _login() async {
    if (_isLoggingIn) return;

    final username = usernameController.text.trim();
    final password = passwordController.text;

    // Validate required fields
    if (username.isEmpty || password.isEmpty) {
      _showMessage(
        'Please enter your username and password.',
        title: 'Missing Information',
        type: AppMessageType.error,
      );
      return;
    }

    setState(() {
      _isLoggingIn = true;
    });

    try {
      // Call the real backend API
      final result = await _authService.login(
        username: username,
        password: password,
      );

      debugPrint('LOGIN API SUCCESS');
      debugPrint('Account-level login response parsed successfully');
      debugPrint('Number of institutes: ${result.institutes.length}');
      debugPrint('Must change password: ${result.mustChangePassword}');

      if (!mounted) return;

      // Save tokens securely
      await _tokenStorageService.clearTokens();

      await _tokenStorageService.saveAccountTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );

      // Keep the existing token methods working.
      await _tokenStorageService.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      if (!mounted) return;

      if (result.mustChangePassword) {
        await _showMessage(
          'You are using a temporary password. You need to reset your password before accessing the system.',
          title: 'Password Reset Required',
          type: AppMessageType.info,
        );

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ForgotPasswordScreen(initialUsername: username),
          ),
        );

        return;
      }

      // The user must have at least one accessible institute.
      if (result.institutes.isEmpty) {
        _showMessage(
          'No accessible institutes were returned for this account.',
          title: 'No Institutes Found',
          type: AppMessageType.error,
        );
        return;
      }

      // Navigate to the existing Select Institute screen.
      Navigator.push(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(name: '/select-institute'),
          builder: (context) => SelectInstituteScreen(
            userName: result.fullName.isNotEmpty
                ? result.fullName
                : result.username,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('========== SIGN IN ERROR ==========');
      debugPrint('Error: $error');
      debugPrintStack(stackTrace: stackTrace);
      debugPrint('===================================');

      if (!mounted) return;

      final errorMessage = error.toString().replaceFirst('Exception: ', '');

      _showMessage(
        errorMessage,
        title: 'Login Failed',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }

  // Future<void> _googleLogin() async {
  //   if (_isLoggingIn) return;

  //   setState(() {
  //     _isLoggingIn = true;
  //   });

  //   try {
  //     // Initialize Google Sign-In once.
  //     if (!_googleSignInInitialized) {
  //       await _googleSignIn.initialize(
  //         serverClientId: '214235151824-aaqiu7d962l82r4pv3nva7innnpke74id.apps.googleusercontent.com',
  //       );

  //       _googleSignInInitialized = true;
  //     }

  //     // Open Google account selection.
  //     final googleUser = await _googleSignIn.authenticate();

  //     // Get Google ID token.
  //     final googleAuth = googleUser.authentication;
  //     final idToken = googleAuth.idToken;
  //     debugPrint('GOOGLE ID TOKEN: $idToken');

  //     if (idToken == null || idToken.isEmpty) {
  //       throw Exception('Unable to obtain Google authentication token.');
  //     }

  //     // Send Google token to IMS backend.
  //     final result = await _authService.googleLogin(
  //       idToken: idToken,
  //       deviceName: 'Flutter Android App',
  //     );

  //     if (!mounted) return;

  //     // Store account-level tokens.
  //     await _tokenStorageService.clearTokens();

  //     await _tokenStorageService.saveAccountTokens(
  //       accessToken: result.accessToken,
  //       refreshToken: result.refreshToken,
  //     );

  //     await _tokenStorageService.saveTokens(
  //       accessToken: result.accessToken,
  //       refreshToken: result.refreshToken,
  //     );

  //     if (!mounted) return;

  //     // Check password-change requirement.
  //     if (result.mustChangePassword) {
  //       _showMessage(
  //         'Your account requires a password change before continuing.',
  //         title: 'Password Change Required',
  //         type: AppMessageType.info,
  //       );
  //       return;
  //     }

  //     // Check institute access.
  //     if (result.institutes.isEmpty) {
  //       _showMessage(
  //         'No accessible institutes were returned for this account.',
  //         title: 'No Institutes Found',
  //         type: AppMessageType.error,
  //       );
  //       return;
  //     }

  //     // Navigate to Select Institute.
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         settings: const RouteSettings(name: '/select-institute'),
  //         builder: (context) => SelectInstituteScreen(
  //           userName: result.fullName.isNotEmpty
  //               ? result.fullName
  //               : result.username,
  //         ),
  //       ),
  //     );
  //   } catch (error, stackTrace) {
  //     debugPrint('========== GOOGLE SIGN IN ERROR ==========');
  //     debugPrint('Error: $error');
  //     debugPrintStack(stackTrace: stackTrace);
  //     debugPrint('==========================================');

  //     if (!mounted) return;

  //     final errorMessage = error.toString().replaceFirst('Exception: ', '');

  //     _showMessage(
  //       errorMessage,
  //       title: 'Login Failed',
  //       type: AppMessageType.error,
  //     );
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isLoggingIn = false;
  //       });
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topSpacing = (constraints.maxHeight * 0.05)
                .clamp(12.0, 35.0)
                .toDouble();

            // final logoSize = (constraints.maxHeight * 0.17)
            //     .clamp(90.0, 135.0)
            //     .toDouble();

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 24,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth < 360 ? 14 : 22,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: topSpacing),

                        // Logo
                        Image.asset(
                          'assets/images/class_logo.png',
                          // width: logoSize,
                          // height: logoSize,
                          width: 200,
                          height: 200,
                          fit: BoxFit.contain,
                        ),

                        const SizedBox(height: 12),

                        // Text(
                        //   'Welcome Back!',
                        //   style: theme.textTheme.headlineSmall?.copyWith(
                        //     fontSize: 23,
                        //     fontWeight: FontWeight.w700,
                        //     color: AppColors.authHeading,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),

                        // const SizedBox(height: 5),

                        // Text(
                        //   'Sign in to continue to The Class',
                        //   textAlign: TextAlign.center,
                        //   style: theme.textTheme.bodyMedium?.copyWith(
                        //     fontSize: 13,
                        //     color: theme.colorScheme.onSurfaceVariant,
                        //   ),
                        // ),

                        // const SizedBox(height: 28),

                        // Username
                        CustomTextField(
                          hint: 'Username or NIC',
                          icon: Icons.person_outline,
                          controller: usernameController,
                        ),

                        const SizedBox(height: 16),

                        // Password
                        TextField(
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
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
                            ),
                          ),
                        ),

                        // Forgot password
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ForgotPasswordScreen(),
                                ),
                              );
                            },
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

                        // Sign in
                        PrimaryButton(
                          text: 'Sign in',
                          isLoading: _isLoggingIn,
                          onPressed: _login,
                        ),

                        const SizedBox(height: 20),

                        // Divider
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Text(
                                'OR',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Google sign in
                        // SizedBox(
                        //   width: double.infinity,
                        //   height: 46,
                        //   child: OutlinedButton(
                        //     onPressed: _isLoggingIn ? null : _googleLogin,
                        //     style: OutlinedButton.styleFrom(
                        //       backgroundColor: theme.colorScheme.surface,
                        //       foregroundColor: AppColors.primary,
                        //       side: BorderSide(color: AppColors.border),
                        //       shape: RoundedRectangleBorder(
                        //         borderRadius: BorderRadius.circular(12),
                        //       ),
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.center,
                        //       children: [
                        //         const FaIcon(FontAwesomeIcons.google, size: 18),
                        //         const SizedBox(width: 10),
                        //         Text(
                        //           'Log in with Google',
                        //           style: AppTextStyles.button.copyWith(
                        //             fontSize: 14,
                        //             color: AppColors.primary,
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

                        // const SizedBox(height: 12),

                        // Register institute
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _isLoggingIn
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegisterInstituteScreen(),
                                      ),
                                    );
                                  },
                            icon: const Icon(
                              Icons.domain_add_outlined,
                              size: 19,
                            ),
                            label: const Text(
                              'Register your institute',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Download User Guide
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _isDownloadingGuide
                                ? null
                                : _downloadUserGuide,
                            icon: _isDownloadingGuide
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.download_outlined, size: 19),
                            label: Text(
                              _isDownloadingGuide
                                  ? 'Downloading...'
                                  : 'Download User Guide',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Support section
                        Text(
                          'Need assistance?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.authHeading,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Wrap(
                          alignment: WrapAlignment.start,
                          spacing: 2,
                          runSpacing: 2,
                          children: [
                            _buildSupportAction(
                              icon: const FaIcon(
                                FontAwesomeIcons.whatsapp,
                                color: Color(0xFF25D366),
                                size: 24,
                              ),
                              label: 'WhatsApp',
                              // label: '',
                              onTap: _openWhatsApp,
                            ),
                            _buildSupportAction(
                              icon: const Icon(
                                Icons.phone_in_talk_rounded,
                                size: 24,
                                color: Color(0xFF1877F2),
                              ),
                              label: 'Call',
                              // label: '',
                              onTap: _callSupport,
                            ),
                            _buildSupportAction(
                              icon: const Icon(
                                Icons.sms_rounded,
                                size: 24,
                                color: Color(0xFF0097A7),
                              ),
                              label: 'SMS',
                              // label: '',
                              onTap: _sendSMS,
                            ),
                            _buildSupportAction(
                              icon: const Icon(
                                Icons.email_rounded,
                                size: 24,
                                color: Color(0xFFEA6A24),
                              ),
                              label: 'Email',
                              // label: '',
                              onTap: _openContactUs,
                            ),
                            _buildSupportAction(
                              icon: const Icon(
                                Icons.language_rounded,
                                size: 24,
                                color: Color(0xFF7047C6),
                              ),
                              label: 'Web',
                              // label: '',
                              onTap: _openWebsite,
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '0716 690690  |  info@theclass.lk',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          '© The Class',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
