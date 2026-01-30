import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/storage_service.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final StorageService storage;

  CalendarBloc(this.storage, DateTime initialMonth)
      : super(CalendarState.initial(initialMonth)) {
    on<CalendarOpened>(_onOpened);
    on<CalendarPrevMonthPressed>(_onPrev);
    on<CalendarNextMonthPressed>(_onNext);
    on<CalendarRefreshRequested>(_onRefresh);
    on<CalendarDayTapped>(_onDayTapped);
  }

  static DateTime _monthOnly(DateTime d) => DateTime(d.year, d.month, 1);
  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _dayKey(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  Future<void> _onOpened(CalendarOpened e, Emitter<CalendarState> emit) async {
    final m = _monthOnly(e.month);
    emit(state.copyWith(loading: true, month: m, clearOpenDay: true));
    await _loadMonth(emit, m);
  }

  Future<void> _onPrev(
      CalendarPrevMonthPressed e, Emitter<CalendarState> emit) async {
    final m = _monthOnly(DateTime(state.month.year, state.month.month - 1, 1));
    emit(state.copyWith(loading: true, month: m, clearOpenDay: true));
    await _loadMonth(emit, m);
  }

  Future<void> _onNext(
      CalendarNextMonthPressed e, Emitter<CalendarState> emit) async {
    final m = _monthOnly(DateTime(state.month.year, state.month.month + 1, 1));
    emit(state.copyWith(loading: true, month: m, clearOpenDay: true));
    await _loadMonth(emit, m);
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
    emit(state.copyWith(loading: true));

    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    // ✅ OBAVEZNO definiraj map (rješava "Undefined name 'map'")
    final map = <String, TherapyCompletion>{};

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (int day = 1; day <= daysInMonth; day++) {
      final d = DateTime(month.year, month.month, day);

      // ✅ Ne seedaj budućnost (inače dobiješ crvene dane unaprijed)
      if (d.isAfter(today)) continue;

      await storage.ensureDaySeeded(d);

      final total = storage.totalCountForDate(d);
      if (total == 0) continue;

      map[_dayKeyLocal(d)] = storage.therapyCompletionForDate(d);
    }

    emit(
      state.copyWith(
        loading: false,
        completionsByDayKey: map,
        clearOpenDay: true,
      ),
    );
  }

  String _dayKeyLocal(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
