import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/storage_service.dart';
import 'day_details_event.dart';
import 'day_details_state.dart';

class DayDetailsBloc extends Bloc<DayDetailsEvent, DayDetailsState> {
  final StorageService storage;

  DayDetailsBloc(this.storage, DateTime date)
      : super(DayDetailsState.initial(_dayOnly(date))) {
    on<DayDetailsOpened>(_onOpen);
    on<DayDetailsReloadRequested>(_onReload);
    on<DayDetailsDeleteItemRequested>(_onDelete);
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _emitForDate(Emitter<DayDetailsState> emit, DateTime date) {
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
      ),
    );
  }

  Future<void> _onOpen(
    DayDetailsOpened event,
    Emitter<DayDetailsState> emit,
  ) async {
    final d = _dayOnly(event.date);
    emit(state.copyWith(loading: true));

    // 🔑 KLJUČNO
    await storage.ensureDaySeeded(d);

    _emitForDate(emit, d);
  }

  Future<void> _onReload(
    DayDetailsReloadRequested event,
    Emitter<DayDetailsState> emit,
  ) async {
    final d = _dayOnly(state.date);

    await storage.ensureDaySeeded(d);
    _emitForDate(emit, d);
  }

  Future<void> _onDelete(
    DayDetailsDeleteItemRequested event,
    Emitter<DayDetailsState> emit,
  ) async {
    final d = _dayOnly(state.date);

    await storage.deleteTherapyItem(
      date: d,
      index: event.index,
    );

    await storage.updateFlamesForToday();

    _emitForDate(emit, d);
  }
}
