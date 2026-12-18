import 'package:flutter/material.dart';

import 'dart:io';

import '../../widgets/common/sign_in_support_section.dart';
import '../../widgets/common/sign_in_header.dart';
import '../../widgets/common/sign_in_form.dart';
import '../../widgets/common/sign_in_layout.dart';

import 'package:device_info_plus/device_info_plus.dart';
// import 'package:provider/provider.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:file_saver/file_saver.dart';
// import '../../providers/theme_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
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

  bool _isLoggingIn = false;
  bool _isDownloadingGuide = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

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

    return SignInLayout(
      child: Column(
        children: [
          // Reusable logo/header
          const SignInHeader(),

          const SizedBox(height: 12),

          // Reusable username, password and sign-in form
          SignInForm(
            usernameController: usernameController,
            passwordController: passwordController,
            usernameHint: 'Username or NIC',
            onSignIn: _login,
            onForgotPassword: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ForgotPasswordScreen(),
                ),
              );
            },
            isLoading: _isLoggingIn,
          ),

          const SizedBox(height: 20),

          // OR divider
          Row(
            children: [
              Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'OR',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
            ],
          ),

          const SizedBox(height: 18),

          // Institute-only registration button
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
                          builder: (context) => const RegisterInstituteScreen(),
                        ),
                      );
                    },
              icon: const Icon(Icons.domain_add_outlined, size: 19),
              label: const Text(
                'Register your institute',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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

          // Existing reusable support section
          SignInSupportSection(
            onDownloadUserGuide: _downloadUserGuide,
            isDownloadingGuide: _isDownloadingGuide,
          ),
        ],
      ),
    );
  }
}
