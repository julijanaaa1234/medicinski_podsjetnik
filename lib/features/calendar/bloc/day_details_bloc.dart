import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/storage_service.dart';
import 'day_details_event.dart';
import 'day_details_state.dart';

class DayDetailsBloc extends Bloc<DayDetailsEvent, DayDetailsState> {
  final StorageService storage;

  DayDetailsBloc(this.storage, DateTime date)
      : super(DayDetailsState.initial(date)) {
    on<DayDetailsOpened>(_onOpen);
    on<DayDetailsReloadRequested>(_onReload);
    on<DayDetailsDeleteItemRequested>(_onDeleteItem);
  }

  DateTime get _d => state.date;

  void _emitForDate(Emitter<DayDetailsState> emit, DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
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
      DayDetailsOpened e, Emitter<DayDetailsState> emit) async {
    emit(state.copyWith(loading: true));
    _emitForDate(emit, e.date);
  }

  Future<void> _onReload(
      DayDetailsReloadRequested e, Emitter<DayDetailsState> emit) async {
    _emitForDate(emit, _d);
  }

  Future<void> _onDeleteItem(
      DayDetailsDeleteItemRequested e, Emitter<DayDetailsState> emit) async {
    await storage.deleteTherapyItem(date: _d, index: e.index);
    await storage.updateFlamesForToday();
    _emitForDate(emit, _d);
  }
}
