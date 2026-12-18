import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';
// import '../screens/teacher_app/teacher_main_screen.dart';
import '../screens/teacher_app/teacher_login_screen.dart';
import '../screens/common/app_splash_screen.dart';

class TeacherApp extends StatelessWidget {
  const TeacherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Teacher App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightThemeFor(
              primaryColor: const Color(0xFF16845A),
              backgroundColor: const Color(0xFFEAF6EF),
            ),
            darkTheme: AppTheme.darkThemeFor(
              primaryColor: const Color(0xFF16845A),
            ),
            themeMode: themeProvider.themeMode,
            // home: const TeacherMainScreen(),
            // home: const TeacherLoginScreen(),
            home: AppSplashScreen(
              appName: 'Teacher',
              accentColor: Colors.green,
              nextScreen: const TeacherLoginScreen(),
            ),
          );
        },
      ),
    );
  }
}
