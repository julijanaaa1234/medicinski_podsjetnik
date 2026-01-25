import 'package:equatable/equatable.dart';
import '../domain/home_mood_type.dart';

class HomeState extends Equatable {
  final bool loading;
  final int takenToday;
  final int totalToday;
  final MoodType mood;
  final String moodNote;

  const HomeState({
    required this.loading,
    required this.takenToday,
    required this.totalToday,
    required this.mood,
    required this.moodNote,
  });

  factory HomeState.initial() => const HomeState(
        loading: true,
        takenToday: 0,
        totalToday: 0,
        mood: MoodType.good,
        moodNote: '',
      );

  HomeState copyWith({
    bool? loading,
    int? takenToday,
    int? totalToday,
    MoodType? mood,
    String? moodNote,
  }) {
    return HomeState(
      loading: loading ?? this.loading,
      takenToday: takenToday ?? this.takenToday,
      totalToday: totalToday ?? this.totalToday,
      mood: mood ?? this.mood,
      moodNote: moodNote ?? this.moodNote,
    );
  }

  @override
  List<Object?> get props => [loading, takenToday, totalToday, mood, moodNote];
}
