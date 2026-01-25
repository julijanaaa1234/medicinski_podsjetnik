import 'package:equatable/equatable.dart';
import 'package:medicinski_podsjetnik/features/home/domain/home_mood_type.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested();
}

class HomeMoodChanged extends HomeEvent {
  final MoodType mood;
  const HomeMoodChanged(this.mood);

  @override
  List<Object?> get props => [mood];
}

class HomeMoodNoteSaved extends HomeEvent {
  final String note;
  const HomeMoodNoteSaved(this.note);

  @override
  List<Object?> get props => [note];
}
