import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/storage_service.dart';
import 'bloc/add_reminder_bloc.dart';
import 'bloc/add_reminder_event.dart';
import 'bloc/add_reminder_state.dart';

class AddReminderScreen extends StatelessWidget {
  final DateTime date;
  const AddReminderScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddReminderBloc(
        storage: StorageService(),
        day: date,
      )..add(AddReminderOpened(date)),
      child: const _AddReminderView(),
    );
  }
}

class _AddReminderView extends StatelessWidget {
  const _AddReminderView();

  Future<void> _pickTime(BuildContext context, TimeOfDay initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    if (!context.mounted) return;

    context.read<AddReminderBloc>().add(AddReminderTimeChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddReminderBloc, AddReminderState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == AddReminderStatus.success) {
          Navigator.pop(context);
        }
        if (state.status == AddReminderStatus.failure &&
            (state.errorMessage ?? '').isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Dodaj terapiju')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Naziv lijeka'),
                  onChanged: (v) => context
                      .read<AddReminderBloc>()
                      .add(AddReminderNameChanged(v)),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(labelText: 'Doza'),
                  onChanged: (v) => context
                      .read<AddReminderBloc>()
                      .add(AddReminderDoseChanged(v)),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Vrijeme'),
                  subtitle: Text(state.time.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () => _pickTime(context, state.time),
                ),
                const SizedBox(height: 12),
                const Text('Učestalost'),
                const SizedBox(height: 6),
                DropdownButton<ReminderFrequencyPreset>(
                  value: state.frequencyPreset,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: ReminderFrequencyPreset.everyDay,
                      child: Text('Svaki dan'),
                    ),
                    DropdownMenuItem(
                      value: ReminderFrequencyPreset.weekdays,
                      child: Text('Radni dani (pon–pet)'),
                    ),
                    DropdownMenuItem(
                      value: ReminderFrequencyPreset.custom,
                      child: Text('Prilagođeno'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      context
                          .read<AddReminderBloc>()
                          .add(AddReminderFrequencyPresetChanged(v));
                    }
                  },
                ),
                if (state.frequencyPreset == ReminderFrequencyPreset.custom)
                  Wrap(
                    spacing: 6,
                    children: List.generate(7, (i) {
                      final wd = i + 1;
                      final labels = ['P', 'U', 'S', 'Č', 'P', 'S', 'N'];
                      final selected = state.weekdays.contains(wd);
                      return ChoiceChip(
                        label: Text(labels[i]),
                        selected: selected,
                        onSelected: (_) => context
                            .read<AddReminderBloc>()
                            .add(AddReminderWeekdayToggled(wd)),
                      );
                    }),
                  ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.status == AddReminderStatus.saving
                        ? null
                        : () => context
                            .read<AddReminderBloc>()
                            .add(const AddReminderSavePressed()),
                    child: Text(
                      state.status == AddReminderStatus.saving
                          ? 'Spremam...'
                          : 'Spremi',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
