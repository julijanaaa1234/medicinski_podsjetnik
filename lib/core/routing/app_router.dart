import 'package:flutter/material.dart';

import 'package:medicinski_podsjetnik/core/auth/auth_screen.dart';
import 'package:medicinski_podsjetnik/features/onboarding/onboarding_screen.dart';

import 'package:medicinski_podsjetnik/features/home/home_screen.dart';
import 'package:medicinski_podsjetnik/features/settings/settings_screen.dart';
import 'package:medicinski_podsjetnik/features/calendar/calendar_screen.dart';
import 'package:medicinski_podsjetnik/features/day_details/day_details_screen.dart';
import 'package:medicinski_podsjetnik/features/therapy/therapy_screen.dart';
import 'package:medicinski_podsjetnik/features/add_reminder/add_reminder_screen.dart';

import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case AppRoutes.auth:
        return MaterialPageRoute(builder: (_) => const AuthScreen());

      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case AppRoutes.calendar:
        return MaterialPageRoute(builder: (_) => const CalendarScreen());

      case AppRoutes.dayDetails:
        {
          final date =
              _requireDateTime(settings.arguments, fallback: DateTime.now());
          return MaterialPageRoute(
              builder: (_) => DayDetailsScreen(date: date));
        }

      case AppRoutes.therapy:
        {
          return MaterialPageRoute(builder: (_) => const TherapyScreen());
        }

      case AppRoutes.addReminder:
        {
          final date =
              _requireDateTime(settings.arguments, fallback: DateTime.now());
          return MaterialPageRoute(
              builder: (_) => AddReminderScreen(date: date));
        }

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text('404'))),
        );
    }
  }

  static DateTime _requireDateTime(Object? arg, {required DateTime fallback}) {
    if (arg is DateTime) return DateTime(arg.year, arg.month, arg.day);
    return DateTime(fallback.year, fallback.month, fallback.day);
  }
}
