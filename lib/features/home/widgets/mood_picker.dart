import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

enum HomeMoodType { great, good, ok, bad, awful }

class HomeMoodPicker extends StatelessWidget {
  final bool compact;
  final HomeMoodType initial;
  final ValueChanged<HomeMoodType> onChanged;
  final VoidCallback onEdit;

  const HomeMoodPicker({
    super.key,
    required this.compact,
    required this.initial,
    required this.onChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final options = const <_MoodOpt>[
      _MoodOpt(HomeMoodType.great, '😄', 'Odlično'),
      _MoodOpt(HomeMoodType.good, '😊', 'Dobro'),
      _MoodOpt(HomeMoodType.ok, '😐', 'OK'),
      _MoodOpt(HomeMoodType.bad, '😕', 'Loše'),
      _MoodOpt(HomeMoodType.awful, '😔', 'Jako loše'),
    ];

    final w = MediaQuery.of(context).size.width;

    // pokušaj stati u jedan red:
    // na manjim ekranima smanji emoji i font
    final emojiSize = w < 380 ? 18.0 : (compact ? 19.0 : 20.0);
    final labelSize = w < 380 ? 10.0 : 11.0;
    final chipW = w < 380 ? 58.0 : 64.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header + Uredi (diskretno)
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Raspoloženje',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text('Uredi'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 1 red: ako baš ne stane, ima horizontalni scroll, ali i dalje je "jedan red"
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((o) {
                final selected = o.type == initial;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onChanged(o.type),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: chipW,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFF2F7FF)
                            : const Color(0xFFF7F8FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(o.emoji, style: TextStyle(fontSize: emojiSize)),
                          const SizedBox(height: 4),
                          Text(
                            o.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: labelSize,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? AppColors.primary
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodOpt {
  final HomeMoodType type;
  final String emoji;
  final String label;
  const _MoodOpt(this.type, this.emoji, this.label);
}
