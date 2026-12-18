import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/common/app_splash_screen.dart';
import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';
// import '../screens/student_app/student_notices_screen.dart';
import '../screens/student_app/student_login_screen.dart';

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Student App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightThemeFor(
              primaryColor: const Color(0xFFE68A24),
              backgroundColor: const Color(0xFFFFF5E9),
            ),
            darkTheme: AppTheme.darkThemeFor(
              primaryColor: const Color(0xFFE68A24),
            ),
            themeMode: themeProvider.themeMode,
            // home: const StudentNoticesScreen(),
            // home: const StudentLoginScreen(),
            home: AppSplashScreen(
              appName: 'Student',
              accentColor: Colors.orange,
              nextScreen: const StudentLoginScreen(),
            ),
          );
        },
      ),
    );
  }
}
