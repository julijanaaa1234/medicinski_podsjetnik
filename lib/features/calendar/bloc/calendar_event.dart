import 'package:equatable/equatable.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => [];
}

class CalendarOpened extends CalendarEvent {
  final DateTime month;
  const CalendarOpened(this.month);

  @override
  List<Object?> get props => [month];
}

class CalendarPrevMonthPressed extends CalendarEvent {
  const CalendarPrevMonthPressed();
}

class CalendarNextMonthPressed extends CalendarEvent {
  const CalendarNextMonthPressed();
}

class CalendarRefreshRequested extends CalendarEvent {
  const CalendarRefreshRequested();
}

class CalendarDayTapped extends CalendarEvent {
  final DateTime date;
  const CalendarDayTapped(this.date);

  @override
  List<Object?> get props => [date];
}
