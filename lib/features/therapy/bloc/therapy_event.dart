import 'package:equatable/equatable.dart';

abstract class TherapyEvent extends Equatable {
  const TherapyEvent();
  @override
  List<Object?> get props => [];
}

class TherapyOpened extends TherapyEvent {
  final DateTime date;
  const TherapyOpened(this.date);

  @override
  List<Object?> get props => [date];
}

class TherapyReloadRequested extends TherapyEvent {
  final DateTime date;
  const TherapyReloadRequested(this.date);

  @override
  List<Object?> get props => [date];
}

class TherapyStatusChanged extends TherapyEvent {
  final DateTime date;
  final int index;
  final String status; // 'taken' | 'notTaken' | 'skipped'
  const TherapyStatusChanged({
    required this.date,
    required this.index,
    required this.status,
  });

  @override
  List<Object?> get props => [date, index, status];
}

class TherapyDeleteConfirmed extends TherapyEvent {
  final DateTime date;
  final int index;
  const TherapyDeleteConfirmed({
    required this.date,
    required this.index,
  });

  @override
  List<Object?> get props => [date, index];
}
