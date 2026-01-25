import 'package:equatable/equatable.dart';
import '../../../core/storage/storage_service.dart';

class TherapyState extends Equatable {
  final DateTime date;
  final bool loading;
  final List<Map<String, dynamic>> items;
  final TherapyCompletion completion;
  final int taken;
  final int total;
  final String? message; // za snackbars (opcionalno)

  const TherapyState({
    required this.date,
    required this.loading,
    required this.items,
    required this.completion,
    required this.taken,
    required this.total,
    this.message,
  });

  factory TherapyState.initial(DateTime date) {
    return TherapyState(
      date: date,
      loading: true,
      items: const [],
      completion: TherapyCompletion.none,
      taken: 0,
      total: 0,
      message: null,
    );
  }

  TherapyState copyWith({
    DateTime? date,
    bool? loading,
    List<Map<String, dynamic>>? items,
    TherapyCompletion? completion,
    int? taken,
    int? total,
    String? message,
    bool clearMessage = false,
  }) {
    return TherapyState(
      date: date ?? this.date,
      loading: loading ?? this.loading,
      items: items ?? this.items,
      completion: completion ?? this.completion,
      taken: taken ?? this.taken,
      total: total ?? this.total,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props =>
      [date, loading, items, completion, taken, total, message];
}
