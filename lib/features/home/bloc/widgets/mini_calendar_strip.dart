import 'package:flutter/material.dart';
import 'package:medicinski_podsjetnik/core/theme/colors.dart';

class MiniCalendarStrip extends StatelessWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  const MiniCalendarStrip({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // 7 dana: -3 do +3 oko selected
    final days = List.generate(7, (i) => selected.add(Duration(days: i - 3)));

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final d = days[i];
          final isSel = _isSameDay(d, selected);

          final borderColor = isSel ? AppColors.primary : AppColors.border;
          final bgColor =
              isSel ? AppColors.primary.withOpacity(0.10) : Colors.white;

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onSelected(DateTime(d.year, d.month, d.day)),
            child: Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
                color: bgColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${d.day}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _weekdayShort(d.weekday),
                    style: TextStyle(
                      color:
                          isSel ? AppColors.primaryDark : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _weekdayShort(int w) {
    switch (w) {
      case DateTime.monday:
        return 'Pon';
      case DateTime.tuesday:
        return 'Uto';
      case DateTime.wednesday:
        return 'Sri';
      case DateTime.thursday:
        return 'Čet';
      case DateTime.friday:
        return 'Pet';
      case DateTime.saturday:
        return 'Sub';
      case DateTime.sunday:
        return 'Ned';
      default:
        return '';
    }
  }
}
