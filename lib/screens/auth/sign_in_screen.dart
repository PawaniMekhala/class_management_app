import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:google_sign_in/google_sign_in.dart';

// import '../../providers/theme_provider.dart';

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

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      // Appearance icon
                      // Align(
                      //   alignment: Alignment.topRight,
                      //   child: Consumer<ThemeProvider>(
                      //     builder: (context, themeProvider, child) {
                      //       return IconButton(
                      //         tooltip: themeProvider.isDarkMode
                      //             ? 'Switch to light mode'
                      //             : 'Switch to dark mode',
                      //         onPressed: themeProvider.toggleTheme,
                      //         icon: Icon(
                      //           themeProvider.isDarkMode
                      //               ? Icons.light_mode_outlined
                      //               : Icons.dark_mode_outlined,
                      //           color: Theme.of(context).colorScheme.onSurface,
                      //           size: 19,
                      //         ),
                      //       );
                      //     },
                      //   ),
                      // ),

                      const SizedBox(height: 62),

                      Image.asset(
                        'assets/images/class_logo.png',
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 10),

                      // Username or NIC
                      CustomTextField(
                        hint: 'Username or NIC',
                        icon: Icons.person_outline,
                        controller: usernameController,
                      ),

                      const SizedBox(height: 11),

                      // Password with visibility toggle
                      TextField(
                        controller: passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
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

                      //Forgot Password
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
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Sign in
                      PrimaryButton(
                        text: 'Sign in',
                        isLoading: _isLoggingIn,
                        onPressed: _login,
                      ),

                      const SizedBox(height: 10),

                      // Divider with "or"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'or',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 9,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),

                      const SizedBox(height: 9),

                      // // Google sign-in placeholder
                      // SizedBox(
                      //   width: double.infinity,
                      //   height: 34,
                      //   child: OutlinedButton(
                      //     onPressed: _isLoggingIn ? null : _googleLogin,

                      //     style: OutlinedButton.styleFrom(
                      //       backgroundColor: Theme.of(context)
                      //           .colorScheme
                      //           .surface,
                      //       foregroundColor: Theme.of(context)
                      //           .colorScheme
                      //           .onSurface,
                      //       side: BorderSide(color: AppColors.border),
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(20),
                      //       ),
                      //     ),
                      //     child: Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       // children: [
                      //       //   const FaIcon(
                      //       //     FontAwesomeIcons.google,
                      //       //     // color: Color(0xFF4285F4),
                      //       //     size: 18,
                      //       //   ),
                      //       //   const SizedBox(width: 5),
                      //       //   Flexible(
                      //       //     child: Text(
                      //       //       'Log In with Google',
                      //       //       overflow: TextOverflow.ellipsis,
                      //       //       style: AppTextStyles.caption.copyWith(
                      //       //         fontSize: 10,
                      //       //       ),
                      //       //     ),
                      //       //   ),
                      //       // ],
                      //     ),
                      //   ),
                      // ),

                      // const SizedBox(height: 8),

                      // Register institute placeholder
                      SizedBox(
                        width: double.infinity,
                        height: 29,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterInstituteScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.domain_add_outlined, size: 14),
                          label: const Text(
                            'Register your institute',
                            style: TextStyle(fontSize: 10),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),

                      // const SizedBox(height: 12),

                      // Server address
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   children: [
                      //     Icon(
                      //       Icons.dns_outlined,
                      //       size: 12,
                      //       color: AppColors.primary,
                      //     ),
                      //     const SizedBox(width: 5),
                      //     Flexible(
                      //       child: Text(
                      //         'Server: mcleapi.dtl.lk',
                      //         overflow: TextOverflow.ellipsis,
                      //         style: AppTextStyles.caption.copyWith(
                      //           fontSize: 9,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
