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

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  _MoodUi _uiForMood(MoodType t) {
    switch (t) {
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

  MoodType _moodTypeFromLabel(String? label) {
    switch ((label ?? '').trim()) {
      case 'Odlično':
        return MoodType.great;
      case 'Dobro':
        return MoodType.good;
      case 'OK':
        return MoodType.ok;
      case 'Loše':
        return MoodType.bad;
      case 'Jako loše':
        return MoodType.awful;
      default:
        return MoodType.good;
    }
  }

  Future<void> _onLoad(
    HomeLoadRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    try {
      final today = _dayOnly(DateTime.now());

      // 🔑 da se dan automatski popuni iz master reminders (ako treba)
      await storage.ensureDaySeeded(today);

      final takenToday = storage.takenCountForDate(today);
      final totalToday = storage.totalCountForDate(today);

      // mood za danas (ako postoji)
      final moodMap = storage.moodForDate(today);
      final moodLabel = (moodMap?['label'] as String?)?.toString();
      final moodNote = (moodMap?['note'] as String?)?.toString() ?? '';

      final moodType = _moodTypeFromLabel(moodLabel);

      emit(
        state.copyWith(
          loading: false,
          takenToday: takenToday,
          totalToday: totalToday,
          mood: moodType,
          moodNote: moodNote,
        ),
      );
    } catch (_) {
      // fallback: samo ugasi loading, da UI ne ostane zaključan
      emit(state.copyWith(loading: false));
    }
  }

  Future<void> _onMoodChanged(
    HomeMoodChanged event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(mood: event.mood));

    try {
      final today = _dayOnly(DateTime.now());
      final ui = _uiForMood(event.mood);

      await storage.saveMoodForDate(
        date: today,
        emoji: ui.emoji,
        label: ui.label,
        note: state.moodNote, // zadrži postojeću bilješku
      );
    } catch (_) {
      // ignore – mood je "nice-to-have"
    }
  }

  Future<void> _onMoodNoteSaved(
    HomeMoodNoteSaved event,
    Emitter<HomeState> emit,
  ) async {
    final note = event.note;
    emit(state.copyWith(moodNote: note));

    try {
      final today = _dayOnly(DateTime.now());
      final ui = _uiForMood(state.mood);

      await storage.saveMoodForDate(
        date: today,
        emoji: ui.emoji,
        label: ui.label,
        note: note,
      );
    } catch (_) {
      // ignore
    }
  }
}

class _MoodUi {
  final String emoji;
  final String label;
  const _MoodUi(this.emoji, this.label);
}
