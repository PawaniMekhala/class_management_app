import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';

import 'institute_app.dart';
import 'teacher_app.dart';
import 'student_app.dart';
import 'parent_app.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Class Management App - Development',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const RoleSelectionScreen(),
          );
        },
      ),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _openApp(BuildContext context, Widget app) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => app));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Development App Launcher'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.school_outlined, size: 70),
              const SizedBox(height: 16),
              const Text(
                'Class Management System',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 35),

              ElevatedButton.icon(
                onPressed: () => _openApp(context, const InstituteApp()),
                icon: const Icon(Icons.business_outlined),
                label: const Text('Institute App'),
              ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () => _openApp(context, const TeacherApp()),
                icon: const Icon(Icons.cast_for_education),
                label: const Text('Teacher App'),
              ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () => _openApp(context, const StudentApp()),
                icon: const Icon(Icons.person_outline),
                label: const Text('Student App'),
              ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () => _openApp(context, const ParentApp()),
                icon: const Icon(Icons.family_restroom),
                label: const Text('Parent App'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
