import 'package:flutter/material.dart';

import 'core/routing/app_router.dart';
import 'core/notifications/notification_service.dart';

class MedPodsjetnikApp extends StatelessWidget {
  const MedPodsjetnikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
