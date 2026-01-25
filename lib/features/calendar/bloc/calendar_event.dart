import 'package:equatable/equatable.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();
  @override
  List<Object?> get props => [];
}

class CalendarOpened extends CalendarEvent {
  final DateTime initialMonth; // bilo koji datum unutar mjeseca
  const CalendarOpened(this.initialMonth);

  @override
  List<Object?> get props => [initialMonth];
}

class CalendarPrevMonthPressed extends CalendarEvent {
  const CalendarPrevMonthPressed();
}

class CalendarNextMonthPressed extends CalendarEvent {
  const CalendarNextMonthPressed();
}

class CalendarMonthChanged extends CalendarEvent {
  final DateTime month; // day=1
  const CalendarMonthChanged(this.month);

  @override
  List<Object?> get props => [month];
}

class CalendarDayTapped extends CalendarEvent {
  final DateTime date;
  const CalendarDayTapped(this.date);

  @override
  List<Object?> get props => [date];
}

class CalendarRefreshRequested extends CalendarEvent {
  const CalendarRefreshRequested();
}
