import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/routing/app_routes.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month; // uvijek 1. u mjesecu

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
  }

  void _prevMonth() =>
      setState(() => _month = DateTime(_month.year, _month.month - 1, 1));
  void _nextMonth() =>
      setState(() => _month = DateTime(_month.year, _month.month + 1, 1));

  String _monthTitle(DateTime d) {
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
      'Prosinac',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }

  Future<void> _openDay(DateTime date) async {
    final changed = await Navigator.pushNamed(
      context,
      AppRoutes.dayDetails,
      arguments: date,
    );
    if (changed == true)
      setState(() {}); // refresh badgeovi ako ih dodaš kasnije
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(title: const Text('Kalendar'), centerTitle: false),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _prevMonth,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _monthTitle(_month),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _nextMonth,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _MonthGrid(month: _month, onTapDay: _openDay),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month; // 1. u mjesecu
  final void Function(DateTime day) onTapDay;

  const _MonthGrid({required this.month, required this.onTapDay});

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(month.year, month.month, 1).weekday; // 1=Mon
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final leading = (firstWeekday - 1); // pon=0
    final totalCells = leading + daysInMonth;
    final rows = ((totalCells / 7).ceil());
    final cellCount = rows * 7;

    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              _Wd('PON'),
              _Wd('UTO'),
              _Wd('SRI'),
              _Wd('ČET'),
              _Wd('PET'),
              _Wd('SUB'),
              _Wd('NED'),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              itemCount: cellCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, i) {
                final dayNum = i - leading + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(month.year, month.month, dayNum);
                final isToday = date == todayKey;

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onTapDay(date),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                      color: isToday ? const Color(0xFFE8F7F3) : Colors.white,
                    ),
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: isToday ? AppColors.primary : Colors.black,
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
}

class _Wd extends StatelessWidget {
  final String t;
  const _Wd(this.t);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          t,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
