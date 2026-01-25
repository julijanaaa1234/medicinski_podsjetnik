import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/storage_service.dart';
import '../domain/home_mood_type.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final StorageService storage;

  HomeBloc(this.storage) : super(HomeState.initial()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeMoodChanged>(_onMoodChanged);
    on<HomeMoodNoteSaved>(_onMoodNoteSaved);
  }

  Future<void> _onLoad(
    HomeLoadRequested event,
    Emitter<HomeState> emit,
  ) async {
    final today = DateTime.now();

    final taken = storage.takenCountForDate(today);
    final total = storage.totalCountForDate(today);

    final savedMood = storage.moodForDate(today);

    final mood =
        _labelToMoodType(savedMood?['label'] as String?) ?? MoodType.good;

    final note = (savedMood?['note'] ?? '') as String;

    emit(
      state.copyWith(
        takenToday: taken,
        totalToday: total,
        mood: mood,
        moodNote: note,
        loading: false,
      ),
    );
  }

  Future<void> _onMoodChanged(
    HomeMoodChanged event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(mood: event.mood));

    final ui = _moodToUi(event.mood);
    await storage.saveMoodForDate(
      date: DateTime.now(),
      emoji: ui.emoji,
      label: ui.label,
      note: state.moodNote,
    );
  }

  Future<void> _onMoodNoteSaved(
    HomeMoodNoteSaved event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(moodNote: event.note));

    final ui = _moodToUi(state.mood);
    await storage.saveMoodForDate(
      date: DateTime.now(),
      emoji: ui.emoji,
      label: ui.label,
      note: event.note,
    );
  }

  // ---------- helpers ----------

  MoodType? _labelToMoodType(String? label) {
    switch (label?.toLowerCase()) {
      case 'odlično':
        return MoodType.great;
      case 'dobro':
        return MoodType.good;
      case 'ok':
        return MoodType.ok;
      case 'loše':
        return MoodType.bad;
      case 'jako loše':
        return MoodType.awful;
      default:
        return null;
    }
  }

  _MoodUi _moodToUi(MoodType m) {
    switch (m) {
      case MoodType.great:
        return const _MoodUi('😄', 'Odlično');
      case MoodType.good:
        return const _MoodUi('😊', 'Dobro');
      case MoodType.ok:
        return const _MoodUi('😐', 'OK');
      case MoodType.bad:
        return const _MoodUi('😕', 'Loše');
      case MoodType.awful:
        return const _MoodUi('😔', 'Jako loše');
    }
  }
}

class _MoodUi {
  final String emoji;
  final String label;
  const _MoodUi(this.emoji, this.label);
}
