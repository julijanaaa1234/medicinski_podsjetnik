import 'package:flutter/material.dart';

class TimePickerTile extends StatelessWidget {
  final String title;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onPick;

  const TimePickerTile({
    super.key,
    required this.title,
    required this.time,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = time.format(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        // ANDROID-ALARM LOOK: dial picker
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
          initialEntryMode: TimePickerEntryMode.dial, // bitno
          helpText: 'Odaberi vrijeme',
          cancelText: 'Odustani',
          confirmText: 'U redu',
          builder: (context, child) {
            // prisili Material 3 izgled i konzistentnost
            return Theme(data: Theme.of(context), child: child!);
          },
        );

        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(formatted, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
