import 'package:flutter/material.dart';

import '../../features/home/home_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/calendar/day_details_screen.dart';
import '../../features/therapy/therapy_screen.dart';
import '../../features/add_reminder/add_reminder_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/documentation/documentation_screen.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.home:
      return MaterialPageRoute(builder: (_) => const HomeScreen());

    case AppRoutes.calendar:
      return MaterialPageRoute(builder: (_) => const CalendarScreen());

    case AppRoutes.dayDetails:
      final date = settings.arguments as DateTime;
      return MaterialPageRoute(builder: (_) => DayDetailsScreen(date: date));

    case AppRoutes.therapy:
      final date = settings.arguments as DateTime? ?? DateTime.now();
      return MaterialPageRoute(builder: (_) => TherapyScreen(date: date));

    case AppRoutes.addReminder:
      final date = settings.arguments as DateTime? ?? DateTime.now();
      return MaterialPageRoute(builder: (_) => AddReminderScreen(date: date));

    case AppRoutes.settings:
      return MaterialPageRoute(builder: (_) => const SettingsScreen());

    case AppRoutes.documentation:
      return MaterialPageRoute(builder: (_) => const DocumentationScreen());

    default:
      return MaterialPageRoute(
        builder: (_) =>
            const Scaffold(body: Center(child: Text('Nepoznata ruta'))),
      );
  }
}

class AppRoutes {
  static const home = '/';
  static const calendar = '/calendar';
  static const dayDetails = '/day';
  static const therapy = '/therapy';
  static const addReminder = '/add-reminder';
  static const settings = '/settings';
  static const documentation = '/documentation';
}
