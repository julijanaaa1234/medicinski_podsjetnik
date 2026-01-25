import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum AddReminderStatus { idle, saving, success, failure }

class AddReminderState extends Equatable {
  final DateTime date; // dayOnly (YYYY-MM-DD 00:00)
  final TimeOfDay time;
  final String name;
  final String dose;

  final AddReminderStatus status;
  final String? errorMessage;

  const AddReminderState({
    required this.date,
    required this.time,
    required this.name,
    required this.dose,
    required this.status,
    this.errorMessage,
  });

  factory AddReminderState.initial(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return AddReminderState(
      date: d,
      time: const TimeOfDay(hour: 8, minute: 0),
      name: '',
      dose: '1 tableta',
      status: AddReminderStatus.idle,
      errorMessage: null,
    );
  }

  bool get isValid => name.trim().isNotEmpty;

  AddReminderState copyWith({
    DateTime? date,
    TimeOfDay? time,
    String? name,
    String? dose,
    AddReminderStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AddReminderState(
      date: date ?? this.date,
      time: time ?? this.time,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [date, time, name, dose, status, errorMessage];
}
