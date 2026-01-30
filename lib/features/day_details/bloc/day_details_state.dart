import 'package:equatable/equatable.dart';
import '../../../core/storage/storage_service.dart';

class DayDetailsState extends Equatable {
  final DateTime date;
  final bool loading;

  final List<Map<String, dynamic>> items;
  final TherapyCompletion completion;

  final int taken;
  final int total;

  const DayDetailsState({
    required this.date,
    required this.loading,
    required this.items,
    required this.completion,
    required this.taken,
    required this.total,
  });

  factory DayDetailsState.initial(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return DayDetailsState(
      date: d,
      loading: true,
      items: const [],
      completion: TherapyCompletion.none,
      taken: 0,
      total: 0,
    );
  }

  DayDetailsState copyWith({
    DateTime? date,
    bool? loading,
    List<Map<String, dynamic>>? items,
    TherapyCompletion? completion,
    int? taken,
    int? total,
  }) {
    return DayDetailsState(
      date: date ?? this.date,
      loading: loading ?? this.loading,
      items: items ?? this.items,
      completion: completion ?? this.completion,
      taken: taken ?? this.taken,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [date, loading, items, completion, taken, total];
}
