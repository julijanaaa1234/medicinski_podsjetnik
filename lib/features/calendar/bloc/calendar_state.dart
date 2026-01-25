import 'package:equatable/equatable.dart';
import '../../../core/storage/storage_service.dart';

class CalendarState extends Equatable {
  final DateTime month; // uvijek day=1
  final bool loading;

  // Map "YYYY-MM-DD" -> TherapyCompletion (samo za dane koji imaju terapiju)
  final Map<String, TherapyCompletion> completionsByDayKey;

  // navigation signal (opcionalno)
  final DateTime? openDay;

  const CalendarState({
    required this.month,
    required this.loading,
    required this.completionsByDayKey,
    this.openDay,
  });

  factory CalendarState.initial(DateTime month) => CalendarState(
        month: DateTime(month.year, month.month, 1),
        loading: true,
        completionsByDayKey: const {},
        openDay: null,
      );

  CalendarState copyWith({
    DateTime? month,
    bool? loading,
    Map<String, TherapyCompletion>? completionsByDayKey,
    DateTime? openDay,
    bool clearOpenDay = false,
  }) {
    return CalendarState(
      month: month ?? this.month,
      loading: loading ?? this.loading,
      completionsByDayKey: completionsByDayKey ?? this.completionsByDayKey,
      openDay: clearOpenDay ? null : (openDay ?? this.openDay),
    );
  }

  @override
  List<Object?> get props => [month, loading, completionsByDayKey, openDay];
}
