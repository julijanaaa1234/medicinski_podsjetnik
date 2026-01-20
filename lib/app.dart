import 'package:flutter/material.dart';
import 'core/routing/app_routes.dart';

class MedPodsjetnikApp extends StatelessWidget {
  const MedPodsjetnikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medicinski Podsjetnik',
      initialRoute: AppRoutes.home,
      onGenerateRoute: onGenerateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
