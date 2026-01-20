import 'package:flutter/material.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/storage/storage_service.dart';
import '../../../core/theme/colors.dart';

class MiniCalendarStrip extends StatefulWidget {
  final bool compact;

  const MiniCalendarStrip({super.key, this.compact = false});

  @override
  State<MiniCalendarStrip> createState() => _MiniCalendarStripState();
}

class _MiniCalendarStripState extends State<MiniCalendarStrip> {
  DateTime _selected = _dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final today = _dateOnly(DateTime.now());
    final days = List.generate(
      7,
      (i) => _dateOnly(today.add(Duration(days: i))),
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: naslov + "Vidi kalendar"
          Row(
            children: [
              const Text(
                'Kalendar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.calendar),
                icon: const Icon(Icons.calendar_month, size: 18),
                label: const Text('Vidi sve'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Horizontal strip
          SizedBox(
            height: widget.compact ? 64 : 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final d = days[i];
                final completion = StorageService().therapyCompletionForDate(d);
                final isSelected = _isSameDate(d, _selected);

                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selected = d),
                  child: Container(
                    width: 56,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : Colors.white,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weekdayHrShort(d),
                            style: TextStyle(
                              fontSize: widget.compact ? 11 : 12,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              if (completion == TherapyCompletion.complete)
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors
                                        .primary, // ili zelenije ako imaš
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              if (completion == TherapyCompletion.partial)
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primary,
                                      width: 2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              if (completion == TherapyCompletion.skipped)
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFD97A7A),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              Text(
                                '${d.day}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color:
                                      completion == TherapyCompletion.complete
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _weekdayHrShort(DateTime d) {
    // DateTime.weekday: Mon=1..Sun=7
    const map = {
      1: 'PON',
      2: 'UTO',
      3: 'SRI',
      4: 'ČET',
      5: 'PET',
      6: 'SUB',
      7: 'NED',
    };
    return map[d.weekday]!;
  }
}
