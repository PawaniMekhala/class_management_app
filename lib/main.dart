import 'package:flutter/material.dart';
import 'package:class_management_app/app/app.dart';
import 'package:class_management_app/core/services/download_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DownloadNotificationService.initialize();

  runApp(const App());
}
