import 'package:equatable/equatable.dart';
import '../../../core/storage/storage_service.dart';

class CalendarState extends Equatable {
  final bool loading;

  /// uvijek day-only, ali čuva mjesec (npr. 2026-01-01)
  final DateTime month;

  /// key = "YYYY-MM-DD" ; value = completion
  final Map<String, TherapyCompletion> completionsByDayKey;

  /// kad user tapne dan, ovdje postavimo datum da screen listener otvori DayDetails
  final DateTime? openDay;

  const CalendarState({
    required this.loading,
    required this.month,
    required this.completionsByDayKey,
    required this.openDay,
  });

  factory CalendarState.initial(DateTime month) {
    final m = DateTime(month.year, month.month, 1);
    return CalendarState(
      loading: true,
      month: m,
      completionsByDayKey: const {},
      openDay: null,
    );
  }

  CalendarState copyWith({
    bool? loading,
    DateTime? month,
    Map<String, TherapyCompletion>? completionsByDayKey,
    DateTime? openDay,
    bool clearOpenDay = false,
  }) {
    return CalendarState(
      loading: loading ?? this.loading,
      month: month ?? this.month,
      completionsByDayKey: completionsByDayKey ?? this.completionsByDayKey,
      openDay: clearOpenDay ? null : (openDay ?? this.openDay),
    );
  }

  @override
  List<Object?> get props => [loading, month, completionsByDayKey, openDay];
}
