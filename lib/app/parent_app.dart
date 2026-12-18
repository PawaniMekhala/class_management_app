import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/common/app_splash_screen.dart';
// import '../screens/parent_app/parent_notice_board_screen.dart';
import '../screens/parent_app/parent_login_screen.dart';
import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';

class ParentApp extends StatelessWidget {
  const ParentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Parent App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightThemeFor(
              primaryColor: const Color(0xFF7546B5),
              backgroundColor: const Color(0xFFF4EEFC),
            ),
            darkTheme: AppTheme.darkThemeFor(
              primaryColor: const Color(0xFF7546B5),
            ),
            themeMode: themeProvider.themeMode,
            // home: const ParentNoticeBoardScreen(),
            // home: const ParentLoginScreen(),
            home: AppSplashScreen(
              appName: 'Parent',
              accentColor: Colors.deepPurple,
              nextScreen: const ParentLoginScreen(),
            ),
          );
        },
      ),
    );
  }
}
