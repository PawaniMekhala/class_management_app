import 'package:flutter/material.dart';

import 'app/institute_app.dart';
import 'core/services/download_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DownloadNotificationService.initialize();

  runApp(const InstituteApp());
}
