import 'package:flutter/material.dart';

import 'app.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Storage prvo (da reschedule može čitati reminders i settings)
  final storage = StorageService();
  await storage.ensureInit();

  final notif = NotificationService();
  await notif.init();

  // Notifikacije init (kanali + permisije + timezone)
  await NotificationService().init();

  // Ako želiš da se sve podsjetnike odmah reschedule-a na startu:
  await NotificationService().rescheduleAllFromStorage(storage);

  runApp(const MedPodsjetnikApp());
}
