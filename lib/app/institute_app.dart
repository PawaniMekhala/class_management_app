import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/common/app_splash_screen.dart';

class InstituteApp extends StatelessWidget {
  const InstituteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Institute App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightThemeFor(
              primaryColor: const Color(0xFF3D5AFE),
              backgroundColor: const Color(0xFFEEF1FF),
            ),
            darkTheme: AppTheme.darkThemeFor(
              primaryColor: const Color(0xFF3D5AFE),
            ),
            themeMode: themeProvider.themeMode,
            // home: const SignInScreen(),
            home: AppSplashScreen(
              appName: 'Institute',
              accentColor: Colors.blue,
              nextScreen: const SignInScreen(),
            ),
          );
        },
      ),
    );
  }
}
