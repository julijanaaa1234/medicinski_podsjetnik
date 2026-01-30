import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/storage/storage_service.dart';

class MonthGrid extends StatelessWidget {
  final DateTime month; // prvi dan mjeseca (npr. 2026-01-01)
  final ValueChanged<DateTime> onDayTap;

  const MonthGrid({super.key, required this.month, required this.onDayTap});

  @override
  Widget build(BuildContext context) {
    final days = _buildCalendarDays(month);

    return Column(
      children: [
        _WeekHeader(),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final d = days[index];
            if (d == null) return _EmptyCell();

            final isInMonth = d.month == month.month;
            final completion = StorageService().therapyCompletionForDate(d);
            final total = StorageService().totalCountForDate(d);
            final taken = StorageService().takenCountForDate(d);

            return _DayCell(
              date: d,
              isInMonth: isInMonth,
              completion: completion,
              taken: taken,
              total: total,
              onTap: () => onDayTap(d),
            );
          },
        ),
      ],
    );
  }

  // Lista duljine 42 (6 tjedana) s null za prazna mjesta
  List<DateTime?> _buildCalendarDays(DateTime month) {
    final first = DateTime(month.year, month.month, 1);

    // Monday=1 ... Sunday=7 ; mi želimo da grid počne s PON
    final leadingEmpty = (first.weekday + 6) % 7; // pon=0 ... ned=6

    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final result = <DateTime?>[];

    // leading
    for (int i = 0; i < leadingEmpty; i++) {
      result.add(null);
    }

    // month days
    for (int d = 1; d <= daysInMonth; d++) {
      result.add(DateTime(month.year, month.month, d));
    }

    // trailing do 42
    while (result.length % 7 != 0) {
      result.add(null);
    }
    while (result.length < 42) {
      result.add(null);
    }

    return result;
  }
}

class _WeekHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const labels = ['P', 'U', 'S', 'Č', 'P', 'S', 'N'];
    return Row(
      children: labels
          .map(
            (e) => Expanded(
              child: Center(
                child: Text(
                  e,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _EmptyCell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool isInMonth;
  final TherapyCompletion completion;
  final int taken;
  final int total;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.isInMonth,
    required this.completion,
    required this.taken,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = _isSameDay(date, DateTime.now());

    final bg = _bgColor(completion);
    final border = isToday ? AppColors.primary : AppColors.border;
    final textColor = isInMonth ? Colors.black : AppColors.textMuted;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Stack(
          children: [
            // Broj dana
            Positioned(
              top: 10,
              left: 10,
              child: Text(
                '${date.day}',
                style: TextStyle(fontWeight: FontWeight.w900, color: textColor),
              ),
            ),

            // Indikator (prazni krug / puni krug / kvadrat)
            Positioned(
              bottom: 8,
              right: 8,
              child: _Indicator(
                completion: completion,
                total: total,
                taken: taken,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _bgColor(TherapyCompletion c) {
    // pozadina neka bude suptilna: bijela kad nema,
    // zelenkasto kad complete, narančasto kad partial,
    // crvenkasto kad missed, sivo kad skipped
    switch (c) {
      case TherapyCompletion.none:
        return Colors.white;
      case TherapyCompletion.complete:
        return Colors.green.withValues(alpha: 0.10);
      case TherapyCompletion.partial:
        return Colors.orange.withValues(alpha: 0.10);
      case TherapyCompletion.missed:
        return Colors.red.withValues(alpha: 0.08);
      case TherapyCompletion.skipped:
        return Colors.grey.withValues(alpha: 0.10);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Indicator extends StatelessWidget {
  final TherapyCompletion completion;
  final int total;
  final int taken;

  const _Indicator({
    required this.completion,
    required this.total,
    required this.taken,
  });

  @override
  Widget build(BuildContext context) {
    // Ako total=0 → prazni krug (uvijek)
    if (total == 0) {
      return const _Ring(color: AppColors.border);
    }

    // Skipped → mali kvadrat
    if (completion == TherapyCompletion.skipped) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: Colors.grey),
        ),
      );
    }

    // Complete → puni krug zelen
    if (completion == TherapyCompletion.complete) {
      return const _Dot(color: Colors.green);
    }

    // Missed → puni krug crvenkast
    if (completion == TherapyCompletion.missed) {
      return const _Dot(color: Colors.red);
    }

    // Partial → prsten narančast
    return const _Ring(color: Colors.orange);
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Ring extends StatelessWidget {
  final Color color;
  const _Ring({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
    );
  }
}
