import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/storage/storage_service.dart';

import 'add_reminder_event.dart';
import 'add_reminder_state.dart';

class AddReminderBloc extends Bloc<AddReminderEvent, AddReminderState> {
  final StorageService storage;

  AddReminderBloc({
    required this.storage,
    required DateTime day,
  }) : super(AddReminderState.initial(_dayOnlyStatic(day))) {
    on<AddReminderOpened>(_onOpened);
    on<AddReminderNameChanged>(_onNameChanged);
    on<AddReminderDoseChanged>(_onDoseChanged);
    on<AddReminderNoteChanged>(_onNoteChanged);
    on<AddReminderTimeChanged>(_onTimeChanged);
    on<AddReminderFrequencyPresetChanged>(_onPresetChanged);
    on<AddReminderWeekdayToggled>(_onWeekdayToggled);
    on<AddReminderSavePressed>(_onSave);
  }

  static DateTime _dayOnlyStatic(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _onOpened(AddReminderOpened event, Emitter<AddReminderState> emit) {
    emit(AddReminderState.initial(_dayOnly(event.day)));
  }

  void _onNameChanged(AddReminderNameChanged e, Emitter<AddReminderState> emit) {
    emit(state.copyWith(name: e.name, clearError: true));
  }

  void _onDoseChanged(AddReminderDoseChanged e, Emitter<AddReminderState> emit) {
    emit(state.copyWith(dose: e.dose, clearError: true));
  }

  void _onNoteChanged(AddReminderNoteChanged e, Emitter<AddReminderState> emit) {
    emit(state.copyWith(note: e.note, clearError: true));
  }

  void _onTimeChanged(AddReminderTimeChanged e, Emitter<AddReminderState> emit) {
    emit(state.copyWith(time: e.time, clearError: true));
  }

  void _onPresetChanged(
    AddReminderFrequencyPresetChanged e,
    Emitter<AddReminderState> emit,
  ) {
    switch (e.preset) {
      case ReminderFrequencyPreset.everyDay:
        emit(state.copyWith(
          frequencyPreset: e.preset,
          weekdays: const [1, 2, 3, 4, 5, 6, 7],
          clearError: true,
        ));
        break;

      case ReminderFrequencyPreset.weekdays:
        emit(state.copyWith(
          frequencyPreset: e.preset,
          weekdays: const [1, 2, 3, 4, 5],
          clearError: true,
        ));
        break;

      case ReminderFrequencyPreset.custom:
        final wd = state.weekdays.isEmpty ? <int>[1, 2, 3, 4, 5] : state.weekdays;
        emit(state.copyWith(
          frequencyPreset: e.preset,
          weekdays: wd,
          clearError: true,
        ));
        break;
    }
  }

  void _onWeekdayToggled(
    AddReminderWeekdayToggled e,
    Emitter<AddReminderState> emit,
  ) {
    final set = state.weekdays.toSet();
    if (set.contains(e.weekday)) {
      set.remove(e.weekday);
    } else {
      set.add(e.weekday);
    }

    final sorted = set.where((d) => d >= 1 && d <= 7).toList()..sort();
    emit(state.copyWith(weekdays: sorted, clearError: true));
  }

  // što zapisujemo u master reminders:
  // - everyDay: [] (StorageService tretira kao everyday)
  // - weekdays: [1..5]
  // - custom: user lista
  List<int> _storageWeekdays() {
    switch (state.frequencyPreset) {
      case ReminderFrequencyPreset.everyDay:
        return const [];
      case ReminderFrequencyPreset.weekdays:
        return const [1, 2, 3, 4, 5];
      case ReminderFrequencyPreset.custom:
        return state.weekdays.where((d) => d >= 1 && d <= 7).toList()..sort();
    }
  }

  bool _appliesToDate(DateTime date, List<int> weekdays) {
    if (weekdays.isEmpty) return true; // everyday
    return weekdays.contains(date.weekday);
  }

  Future<void> _onSave(
    AddReminderSavePressed event,
    Emitter<AddReminderState> emit,
  ) async {
    if (!state.isValid) {
      emit(state.copyWith(
        status: AddReminderStatus.failure,
        errorMessage: 'Unesi naziv lijeka.',
      ));
      return;
    }

    if (state.frequencyPreset == ReminderFrequencyPreset.custom && state.weekdays.isEmpty) {
      emit(state.copyWith(
        status: AddReminderStatus.failure,
        errorMessage: 'Odaberi barem jedan dan u tjednu.',
      ));
      return;
    }

    emit(state.copyWith(status: AddReminderStatus.saving, clearError: true));

    try {
      final date = _dayOnly(state.date);
      final timeStr = _hhmm(state.time);
      final wdForStorage = _storageWeekdays();

      // 1) MASTER reminder (V2)
      final reminderId = await storage.addReminderV2(
        name: state.name.trim(),
        time: timeStr,
        weekdays: wdForStorage,
        kind: ReminderKinds.pill,
        dose: state.dose.trim().isEmpty ? '1 tableta' : state.dose.trim(),
        note: state.note.trim(),
        active: true,
      );

      // 2) Evidencija za odabrani datum (ako vrijedi taj dan)
      await storage.ensureDaySeeded(date);

      final applies = _appliesToDate(date, wdForStorage);
      if (applies) {
        final list = storage.therapyForDate(date);
        final already = list.any((e) => (e['reminderId'] ?? '').toString() == reminderId);

        if (!already) {
          final updated = [
            ...list,
            <String, dynamic>{
              'reminderId': reminderId,
              'time': timeStr,
              'name': state.name.trim(),
              'dose': state.dose.trim().isEmpty ? '1 tableta' : state.dose.trim(),
              'note': state.note.trim(),
              'status': 'notTaken',
            }
          ]..sort((a, b) => (a['time'] ?? '').toString().compareTo((b['time'] ?? '').toString()));

          await storage.saveTherapyForDate(date, updated);
        }
      }

      // 3) Zakazivanje PRE(+30min) + ALARM (točno vrijeme)
      final notif = NotificationService();
      final payload = <String, String>{
        'reminderId': reminderId,
        'name': state.name.trim(),
        'dose': state.dose.trim().isEmpty ? '1 tableta' : state.dose.trim(),
        'note': state.note.trim(),
      };

      if (wdForStorage.isEmpty) {
        await notif.scheduleDaily(
          reminderId: reminderId,
          title: 'Vrijeme za lijek',
          body: '${payload['name']} – ${payload['dose']}',
          time: state.time,
          payload: payload,
        );
      } else {
        await notif.scheduleWeekly(
          reminderId: reminderId,
          title: 'Vrijeme za lijek',
          body: '${payload['name']} – ${payload['dose']}',
          time: state.time,
          weekdays: wdForStorage,
          payload: payload,
        );
      }

      emit(state.copyWith(status: AddReminderStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: AddReminderStatus.failure,
        errorMessage: 'Greška pri spremanju: $e',
      ));
    }
  }
}
