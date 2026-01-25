import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/storage_service.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final StorageService storage;

  CalendarBloc(this.storage, DateTime initialMonth)
      : super(CalendarState.initial(initialMonth)) {
    on<CalendarOpened>(_onOpen);
    on<CalendarPrevMonthPressed>(_onPrev);
    on<CalendarNextMonthPressed>(_onNext);
    on<CalendarMonthChanged>(_onMonthChanged);
    on<CalendarDayTapped>(_onDayTapped);
    on<CalendarRefreshRequested>(_onRefresh);
  }

  Future<void> _onOpen(CalendarOpened e, Emitter<CalendarState> emit) async {
    emit(state.copyWith(loading: true, clearOpenDay: true));
    await _loadMonth(
        emit, DateTime(e.initialMonth.year, e.initialMonth.month, 1));
  }

  Future<void> _onPrev(
      CalendarPrevMonthPressed e, Emitter<CalendarState> emit) async {
    final prev = DateTime(state.month.year, state.month.month - 1, 1);
    add(CalendarMonthChanged(prev));
  }

  Future<void> _onNext(
      CalendarNextMonthPressed e, Emitter<CalendarState> emit) async {
    final next = DateTime(state.month.year, state.month.month + 1, 1);
    add(CalendarMonthChanged(next));
  }

  Future<void> _onMonthChanged(
      CalendarMonthChanged e, Emitter<CalendarState> emit) async {
    emit(state.copyWith(loading: true, month: e.month, clearOpenDay: true));
    await _loadMonth(emit, e.month);
  }

  Future<void> _onRefresh(
      CalendarRefreshRequested e, Emitter<CalendarState> emit) async {
    emit(state.copyWith(loading: true, clearOpenDay: true));
    await _loadMonth(emit, state.month);
  }

  void _onDayTapped(CalendarDayTapped e, Emitter<CalendarState> emit) {
    emit(state.copyWith(openDay: _dayOnly(e.date)));
  }

  Future<void> _loadMonth(Emitter<CalendarState> emit, DateTime month) async {
    // Uzimamo sve dane iz storage.therapyByDay i filtriramo na ovaj mjesec.
    final map = storage.therapyByDay; // { "YYYY-MM-DD": [ ... ] }

    final completions = <String, TherapyCompletion>{};
    map.forEach((key, value) {
      // key je "YYYY-MM-DD"
      final dt = _parseDayKey(key);
      if (dt == null) return;
      if (dt.year == month.year && dt.month == month.month) {
        completions[key] = storage.therapyCompletionForDate(dt);
      }
    });

    emit(
      state.copyWith(
        month: month,
        loading: false,
        completionsByDayKey: completions,
        clearOpenDay: true,
      ),
    );
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime? _parseDayKey(String key) {
    // očekujemo "YYYY-MM-DD"
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }
}
