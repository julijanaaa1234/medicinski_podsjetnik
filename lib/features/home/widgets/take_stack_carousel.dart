import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

class TakeItem {
  final TimeOfDay time;
  final String title;
  final String subtitle;

  const TakeItem({
    required this.time,
    required this.title,
    required this.subtitle,
  });
}

class TakeStackCarousel extends StatefulWidget {
  final List<TakeItem> items;

  const TakeStackCarousel({super.key, required this.items});

  @override
  State<TakeStackCarousel> createState() => _TakeStackCarouselState();
}

class _TakeStackCarouselState extends State<TakeStackCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.90);
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return _EmptyTakeState();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Za uzeti',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final item = widget.items[i];
                final isActive = i == _index;

                return AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  scale: isActive ? 1.0 : 0.94,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: isActive ? 1.0 : 0.55,
                    child: _TakeCard(item: item),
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

class _TakeCard extends StatelessWidget {
  final TakeItem item;

  const _TakeCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final time = item.time.format(context);

    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Vrijeme badge (NE boja teme)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF2F6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD7DDE6)),
            ),
            child: Text(
              time,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),

          // Lijek + doza (kao notifikacija)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _EmptyTakeState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'Nema terapije za uzeti.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
