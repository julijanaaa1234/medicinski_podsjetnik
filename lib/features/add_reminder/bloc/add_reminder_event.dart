import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'add_reminder_state.dart';

abstract class AddReminderEvent extends Equatable {
  const AddReminderEvent();

  @override
  List<Object?> get props => [];
}

class AddReminderOpened extends AddReminderEvent {
  final DateTime day;
  const AddReminderOpened(this.day);

  @override
  List<Object?> get props => [day];
}

class AddReminderNameChanged extends AddReminderEvent {
  final String name;
  const AddReminderNameChanged(this.name);

  @override
  List<Object?> get props => [name];
}

class AddReminderDoseChanged extends AddReminderEvent {
  final String dose;
  const AddReminderDoseChanged(this.dose);

  @override
  List<Object?> get props => [dose];
}

class AddReminderTimeChanged extends AddReminderEvent {
  final TimeOfDay time;
  const AddReminderTimeChanged(this.time);

  @override
  List<Object?> get props => [time];
}

class AddReminderNoteChanged extends AddReminderEvent {
  final String note;
  const AddReminderNoteChanged(this.note);

  @override
  List<Object?> get props => [note];
}

class AddReminderFrequencyPresetChanged extends AddReminderEvent {
  final ReminderFrequencyPreset preset;
  const AddReminderFrequencyPresetChanged(this.preset);

  @override
  List<Object?> get props => [preset];
}

class AddReminderWeekdayToggled extends AddReminderEvent {
  final int weekday; // 1..7
  const AddReminderWeekdayToggled(this.weekday);

  @override
  List<Object?> get props => [weekday];
}

class AddReminderSavePressed extends AddReminderEvent {
  const AddReminderSavePressed();
}
