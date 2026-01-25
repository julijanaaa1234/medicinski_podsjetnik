import 'package:flutter/material.dart';

import 'package:medicinski_podsjetnik/core/theme/colors.dart';
import 'package:medicinski_podsjetnik/features/home/domain/home_mood_type.dart';

typedef MoodChanged = void Function(MoodType mood);

class MoodPicker extends StatelessWidget {
  final bool compact;
  final MoodType initial;
  final MoodChanged onChanged;
  final VoidCallback onEdit;

  const MoodPicker({
    super.key,
    required this.compact,
    required this.initial,
    required this.onChanged,
    required this.onEdit,
  });

  // const lista -> nema "Constant expression expected" problema
  static const List<_MoodUi> _items = [
    _MoodUi(MoodType.great, '😄', 'Odlično', AppColors.moodGreat),
    _MoodUi(MoodType.good, '😊', 'Dobro', AppColors.moodGood),
    _MoodUi(MoodType.ok, '😐', 'OK', AppColors.moodOk),
    _MoodUi(MoodType.bad, '😕', 'Loše', AppColors.moodBad),
    _MoodUi(MoodType.awful, '😔', 'Jako loše', AppColors.moodAwful),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kako si danas?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(
                tooltip: 'Bilješka',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_note_outlined),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Compact: Wrap / Non-compact: horizontal list
          compact
              ? Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: items
                      .map(
                        (m) => _MoodChip(
                          ui: m,
                          selected: m.type == initial,
                          onTap: () => onChanged(m.type),
                        ),
                      )
                      .toList(),
                )
              : SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final m = items[i];
                      return _MoodChip(
                        ui: m,
                        selected: m.type == initial,
                        onTap: () => onChanged(m.type),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  final _MoodUi ui;
  final bool selected;
  final VoidCallback onTap;

  const _MoodChip({
    required this.ui,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? ui.color.withOpacity(0.12) : Colors.transparent;
    final border = selected ? ui.color : AppColors.border;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ui.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              ui.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodUi {
  final MoodType type;
  final String emoji;
  final String label;
  final Color color;

  const _MoodUi(this.type, this.emoji, this.label, this.color);
}
