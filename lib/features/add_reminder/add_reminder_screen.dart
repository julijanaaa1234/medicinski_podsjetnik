import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';
import 'widgets/time_picker_tile.dart';

class AddReminderScreen extends StatefulWidget {
  final DateTime date;
  const AddReminderScreen({super.key, required this.date});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  final _medName = TextEditingController();
  final _dose = TextEditingController(text: '1 tableta');

  DateTime get _dayOnly =>
      DateTime(widget.date.year, widget.date.month, widget.date.day);

  @override
  void dispose() {
    _medName.dispose();
    _dose.dispose();
    super.dispose();
  }

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    final name = _medName.text.trim();
    final dose = _dose.text.trim().isEmpty ? '1 tableta' : _dose.text.trim();
    final time = _hhmm(_time);

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unesi naziv lijeka.')));
      return;
    }

    final storage = StorageService();

    // 1) spremi u MASTER reminders (ponavlja se svaki dan)
    final reminderId = await storage.addReminder(
      time: time,
      name: name,
      dose: dose,
    );

    // 2) osiguraj da je današnji odabrani dan “seeded”
    await storage.ensureDaySeeded(_dayOnly);

    // 3) (opcionalno) odmah postavi flames za danas ako je to danas
    await storage.updateFlamesForToday();

    // 4) vrati true da parent refresh-a
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dodaj podsjetnik')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _medName,
              decoration: const InputDecoration(
                labelText: 'Naziv lijeka',
                hintText: 'npr. Brufen 400 mg',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dose,
              decoration: const InputDecoration(
                labelText: 'Količina / doza',
                hintText: 'npr. 1 tableta',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TimePickerTile(
              title: 'Vrijeme',
              time: _time,
              onPick: (t) => setState(() => _time = t),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Spremi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
