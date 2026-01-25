import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/storage_service.dart';
import 'add_reminder_event.dart';
import 'add_reminder_state.dart';

class AddReminderBloc extends Bloc<AddReminderEvent, AddReminderState> {
  final StorageService storage;

  AddReminderBloc({
    required this.storage,
    required DateTime day,
  }) : super(AddReminderState.initial(day)) {
    on<AddReminderOpened>(_onOpened);
    on<AddReminderNameChanged>(_onNameChanged);
    on<AddReminderDoseChanged>(_onDoseChanged);
    on<AddReminderTimeChanged>(_onTimeChanged);
    on<AddReminderSavePressed>(_onSave);
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _onOpened(AddReminderOpened event, Emitter<AddReminderState> emit) {
    emit(AddReminderState.initial(_dayOnly(event.day)));
  }

  void _onNameChanged(
      AddReminderNameChanged event, Emitter<AddReminderState> emit) {
    emit(state.copyWith(name: event.name, clearError: true));
  }

  void _onDoseChanged(
      AddReminderDoseChanged event, Emitter<AddReminderState> emit) {
    emit(state.copyWith(dose: event.dose, clearError: true));
  }

  void _onTimeChanged(
      AddReminderTimeChanged event, Emitter<AddReminderState> emit) {
    emit(state.copyWith(time: event.time, clearError: true));
  }

  Future<void> _onSave(
      AddReminderSavePressed event, Emitter<AddReminderState> emit) async {
    if (!state.isValid) {
      emit(
        state.copyWith(
          status: AddReminderStatus.failure,
          errorMessage: 'Unesi naziv lijeka.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AddReminderStatus.saving, clearError: true));

    try {
      // ✅ spremamo u dan koji je u STATE-u
      final dayOnly = _dayOnly(state.date);

      final current = storage.therapyForDate(dayOnly);

      final newItem = <String, dynamic>{
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': state.name.trim(),
        'dose': state.dose.trim().isEmpty ? '1 tableta' : state.dose.trim(),
        'time': _hhmm(state.time),
        'status': 'notTaken',
      };

      final updated = [...current, newItem];

      updated.sort((a, b) {
        final ta = (a['time'] ?? '').toString();
        final tb = (b['time'] ?? '').toString();
        return ta.compareTo(tb);
      });

      await storage.saveTherapyForDate(dayOnly, updated);

      emit(state.copyWith(status: AddReminderStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: AddReminderStatus.failure,
          errorMessage: 'Greška pri spremanju: $e',
        ),
      );
    }
  }
}
