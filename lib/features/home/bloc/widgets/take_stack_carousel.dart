import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';

class TakeStackCarousel extends StatelessWidget {
  final int taken;
  final int total;

  const TakeStackCarousel({
    super.key,
    required this.taken,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (total - taken).clamp(0, 999999);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _StatChip(
            title: 'Ukupno',
            value: '$total',
            icon: Icons.list_alt_outlined,
          ),
          const SizedBox(width: 10),
          _StatChip(
            title: 'Uzeo',
            value: '$taken',
            icon: Icons.check_circle_outline,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppColors.primary.withOpacity(0.10),
                border: Border.all(color: AppColors.primary.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hourglass_bottom_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Preostalo: $remaining',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatChip({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(height: 8),
          Text(title,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
