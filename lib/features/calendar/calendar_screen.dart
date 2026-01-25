import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';

import 'bloc/calendar_bloc.dart';
import 'bloc/calendar_event.dart';
import 'bloc/calendar_state.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return BlocProvider(
      create: (_) =>
          CalendarBloc(StorageService(), now)..add(CalendarOpened(now)),
      child: const _CalendarView(),
    );
  }
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  String _monthTitle(DateTime m) {
    const months = [
      'Siječanj',
      'Veljača',
      'Ožujak',
      'Travanj',
      'Svibanj',
      'Lipanj',
      'Srpanj',
      'Kolovoz',
      'Rujan',
      'Listopad',
      'Studeni',
      'Prosinac'
    ];
    return '${months[m.month - 1]} ${m.year}';
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _dayKey(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  // 0=pon ... 6=ned
  int _weekdayIndexMonFirst(DateTime d) => (d.weekday + 6) % 7;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CalendarBloc, CalendarState>(
      listenWhen: (p, n) => p.openDay != n.openDay && n.openDay != null,
      listener: (context, state) async {
        final day = state.openDay!;
        // OTVORI DayDetails, a kad se vrati -> refresh (da se promjene vide)
        await Navigator.pushNamed(context, AppRoutes.dayDetails,
            arguments: day);
        if (!context.mounted) return;
        context.read<CalendarBloc>().add(const CalendarRefreshRequested());
      },
      builder: (context, state) {
        final month = state.month;
        final firstDay = DateTime(month.year, month.month, 1);
        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

        final leading = _weekdayIndexMonFirst(firstDay);
        final totalCells = ((leading + daysInMonth + 6) / 7).floor() * 7;

        return Scaffold(
          backgroundColor: AppColors.bgLight,
          appBar: AppBar(
            title: const Text('Napredak'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // header mjeseca + strelice
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Prethodni mjesec',
                        onPressed: () => context
                            .read<CalendarBloc>()
                            .add(const CalendarPrevMonthPressed()),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            _monthTitle(month),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sljedeći mjesec',
                        onPressed: () => context
                            .read<CalendarBloc>()
                            .add(const CalendarNextMonthPressed()),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // dani u tjednu
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: const [
                          _Dow('P'),
                          _Dow('U'),
                          _Dow('S'),
                          _Dow('Č'),
                          _Dow('P'),
                          _Dow('S'),
                          _Dow('N'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (state.loading)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: totalCells,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, i) {
                            final dayNum = i - leading + 1;
                            final inMonth =
                                dayNum >= 1 && dayNum <= daysInMonth;

                            if (!inMonth) {
                              return const _DayCell.empty();
                            }

                            final date =
                                DateTime(month.year, month.month, dayNum);
                            final key = _dayKey(date);
                            final completion = state.completionsByDayKey[key];

                            final isToday =
                                _dayOnly(date) == _dayOnly(DateTime.now());

                            return _DayCell(
                              day: dayNum,
                              isToday: isToday,
                              completion:
                                  completion, // null ako nema terapije taj dan
                              onTap: () => context
                                  .read<CalendarBloc>()
                                  .add(CalendarDayTapped(date)),
                            );
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // legenda
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: const [
                      _Legend(dot: Color(0xFFE9F7EF), text: 'U potpunosti'),
                      _Legend(dot: Color(0xFFFFF4E5), text: 'Djelomično'),
                      _Legend(dot: Color(0xFFFFECEC), text: 'Nije uzeto'),
                      _Legend(dot: Color(0xFFF1F3F5), text: 'Preskočeno'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Dow extends StatelessWidget {
  final String t;
  const _Dow(this.t);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          t,
          style: TextStyle(
              fontWeight: FontWeight.w900, color: AppColors.textMuted),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color dot;
  final String text;
  const _Legend({required this.dot, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: dot,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: AppColors.textMuted)),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int? day;
  final bool isToday;
  final TherapyCompletion? completion; // null = nema terapije
  final VoidCallback? onTap;

  const _DayCell({
    required this.day,
    required this.isToday,
    required this.completion,
    required this.onTap,
  });

  const _DayCell.empty()
      : day = null,
        isToday = false,
        completion = null,
        onTap = null;

  Color _bgForCompletion(TherapyCompletion? c) {
    if (c == null) return Colors.white; // nema terapije
    switch (c) {
      case TherapyCompletion.complete:
        return const Color(0xFFE9F7EF);
      case TherapyCompletion.partial:
        return const Color(0xFFFFF4E5);
      case TherapyCompletion.missed:
        return const Color(0xFFFFECEC);
      case TherapyCompletion.skipped:
        return const Color(0xFFF1F3F5);
      case TherapyCompletion.none:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (day == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
      );
    }

    final bg = _bgForCompletion(completion);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isToday ? AppColors.primary : AppColors.border,
            width: isToday ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            '$day',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}
