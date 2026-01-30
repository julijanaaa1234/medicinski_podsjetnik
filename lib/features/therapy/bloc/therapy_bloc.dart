import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/storage_service.dart';
import 'therapy_event.dart';
import 'therapy_state.dart';

class TherapyBloc extends Bloc<TherapyEvent, TherapyState> {
  final StorageService storage;

  TherapyBloc(this.storage, DateTime date)
      : super(TherapyState.initial(_dayOnly(date))) {
    on<TherapyOpened>(_onOpen);
    on<TherapyReloadRequested>(_onReload);
    on<TherapyStatusChanged>(_onStatusChanged);
    on<TherapyDeleteConfirmed>(_onDeleteConfirmed);
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _emitForDate(
    Emitter<TherapyState> emit,
    DateTime date, {
    String? message,
  }) {
    final d = _dayOnly(date);

    final items = storage.therapyForDate(d);
    final completion = storage.therapyCompletionForDate(d);
    final taken =
        items.where((e) => (e['status'] ?? 'notTaken') == 'taken').length;
    final total = items.length;

    emit(
      state.copyWith(
        date: d,
        loading: false,
        items: items,
        completion: completion,
        taken: taken,
        total: total,
        message: message,
      ),
    );
  }

  Future<void> _onOpen(TherapyOpened event, Emitter<TherapyState> emit) async {
    final d = _dayOnly(event.date);
    emit(state.copyWith(loading: true, clearMessage: true));

    // ✅ 1) osiguraj da je dan seedan iz master reminders
    await storage.ensureDaySeeded(d);

    // ✅ 2) tek onda učitaj
    _emitForDate(emit, d);
  }

  Future<void> _onReload(
    TherapyReloadRequested event,
    Emitter<TherapyState> emit,
  ) async {
    final d = _dayOnly(event.date);

    // ✅ seed i na reload (ako je dan bio prazan pa si dodao master/reminder)
    await storage.ensureDaySeeded(d);

    _emitForDate(emit, d);
  }

  Future<void> _onStatusChanged(
    TherapyStatusChanged event,
    Emitter<TherapyState> emit,
  ) async {
    final d = _dayOnly(event.date);

    await storage.updateTherapyItemStatus(
      date: d,
      index: event.index,
      status: event.status,
    );

    // vatrice (logika ti je već dobra)
    await storage.updateFlamesForToday();

    _emitForDate(emit, d);
  }

  Future<void> _onDeleteConfirmed(
    TherapyDeleteConfirmed event,
    Emitter<TherapyState> emit,
  ) async {
    final d = _dayOnly(event.date);

    await storage.deleteTherapyItem(date: d, index: event.index);

    await storage.updateFlamesForToday();

    _emitForDate(emit, d, message: 'Podsjetnik je izbrisan.');
  }
}
