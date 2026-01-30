import 'package:equatable/equatable.dart';

abstract class DayDetailsEvent extends Equatable {
  const DayDetailsEvent();

  @override
  List<Object?> get props => [];
}

class DayDetailsOpened extends DayDetailsEvent {
  final DateTime date;
  const DayDetailsOpened(this.date);

  @override
  List<Object?> get props => [date];
}

class DayDetailsReloadRequested extends DayDetailsEvent {
  const DayDetailsReloadRequested();
}

class DayDetailsDeleteItemRequested extends DayDetailsEvent {
  final int index;
  const DayDetailsDeleteItemRequested(this.index);

  @override
  List<Object?> get props => [index];
}
