import 'package:flutter/material.dart';

import 'core/routing/app_routes.dart';
import 'core/routing/app_router.dart';

class MedPodsjetnikApp extends StatelessWidget {
  const MedPodsjetnikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medicinski Podsjetnik',
      debugShowCheckedModeBanner: false,

      // ✅ ne koristi routes:{} paralelno, samo onGenerateRoute
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
