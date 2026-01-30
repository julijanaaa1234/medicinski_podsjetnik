import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum AddReminderStatus { idle, saving, success, failure }

enum ReminderFrequencyPreset { everyDay, weekdays, custom }

class AddReminderState extends Equatable {
  final DateTime date;

  final String name;
  final String dose;
  final String note;

  final TimeOfDay time;

  final ReminderFrequencyPreset frequencyPreset;
  final List<int> weekdays; // 1..7

  final AddReminderStatus status;
  final String? errorMessage;

  const AddReminderState({
    required this.date,
    required this.name,
    required this.dose,
    required this.note,
    required this.time,
    required this.frequencyPreset,
    required this.weekdays,
    required this.status,
    required this.errorMessage,
  });

  factory AddReminderState.initial(DateTime day) => AddReminderState(
        date: day,
        name: '',
        dose: '',
        note: '',
        time: const TimeOfDay(hour: 8, minute: 0),
        frequencyPreset: ReminderFrequencyPreset.everyDay,
        // za everyDay ovo nije presudno, ali UI može pokazivati sve odabrano
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        status: AddReminderStatus.idle,
        errorMessage: null,
      );

  bool get isValid => name.trim().isNotEmpty;

  AddReminderState copyWith({
    DateTime? date,
    String? name,
    String? dose,
    String? note,
    TimeOfDay? time,
    ReminderFrequencyPreset? frequencyPreset,
    List<int>? weekdays,
    AddReminderStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AddReminderState(
      date: date ?? this.date,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      note: note ?? this.note,
      time: time ?? this.time,
      frequencyPreset: frequencyPreset ?? this.frequencyPreset,
      weekdays: weekdays ?? this.weekdays,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        date.year,
        date.month,
        date.day,
        name,
        dose,
        note,
        time.hour,
        time.minute,
        frequencyPreset,
        weekdays,
        status,
        errorMessage,
      ];
}
