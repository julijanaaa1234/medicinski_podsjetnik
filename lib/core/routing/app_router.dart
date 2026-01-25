import 'package:flutter/material.dart';

import '../../features/home/home_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/calendar/day_details_screen.dart';
import '../../features/therapy/therapy_screen.dart';
import '../../features/add_reminder/add_reminder_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/documentation/documentation_screen.dart';

import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppRoutes.calendar:
        return MaterialPageRoute(builder: (_) => const CalendarScreen());

      case AppRoutes.dayDetails:
        {
          final date = _requireDateTime(
            settings.arguments,
            fallback: DateTime.now(),
          );
          return MaterialPageRoute(
            builder: (_) => DayDetailsScreen(date: date),
          );
        }

      case AppRoutes.therapy:
        {
          final date = _requireDateTime(
            settings.arguments,
            fallback: DateTime.now(),
          );
          return MaterialPageRoute(builder: (_) => TherapyScreen(date: date));
        }

      case AppRoutes.addReminder:
        {
          final date = (settings.arguments as DateTime?) ?? DateTime.now();
          return MaterialPageRoute(
            builder: (_) => AddReminderScreen(date: date),
            settings: settings,
          );
        }

      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case AppRoutes.documentation:
        return MaterialPageRoute(builder: (_) => const DocumentationScreen());

      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }

  static DateTime _requireDateTime(Object? arg, {required DateTime fallback}) {
    if (arg is DateTime) {
      return DateTime(arg.year, arg.month, arg.day);
    }
    // fallback na day-only
    return DateTime(fallback.year, fallback.month, fallback.day);
  }
}
