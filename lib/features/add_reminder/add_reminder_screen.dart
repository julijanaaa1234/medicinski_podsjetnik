import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';

import 'bloc/add_reminder_bloc.dart';
import 'bloc/add_reminder_event.dart';
import 'bloc/add_reminder_state.dart';

import 'widgets/time_picker_tile.dart';

class AddReminderScreen extends StatelessWidget {
  final DateTime date;
  const AddReminderScreen({super.key, required this.date});

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final day = _dayOnly(date);

    return BlocProvider(
      create: (_) => AddReminderBloc(
        storage: StorageService(),
        day: day,
      )..add(AddReminderOpened(day)),
      child: const _AddReminderView(),
    );
  }
}

class _AddReminderView extends StatefulWidget {
  const _AddReminderView();

  @override
  State<_AddReminderView> createState() => _AddReminderViewState();
}

class _AddReminderViewState extends State<_AddReminderView> {
  final _nameCtrl = TextEditingController();
  final _doseCtrl = TextEditingController();

  bool _syncing = false;

  @override
  void initState() {
    super.initState();

    // Controllers -> Eventi (bez petlje)
    _nameCtrl.addListener(() {
      if (_syncing) return;
      context
          .read<AddReminderBloc>()
          .add(AddReminderNameChanged(_nameCtrl.text));
    });

    _doseCtrl.addListener(() {
      if (_syncing) return;
      context
          .read<AddReminderBloc>()
          .add(AddReminderDoseChanged(_doseCtrl.text));
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doseCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(BuildContext context, TimeOfDay initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;

    if (!mounted) return;
    context.read<AddReminderBloc>().add(AddReminderTimeChanged(picked));
  }

  void _syncControllersFromState(AddReminderState s) {
    // BLoC state -> Controllers (kad se screen prvi put otvori / reload)
    _syncing = true;

    if (_nameCtrl.text != s.name) _nameCtrl.text = s.name;
    if (_doseCtrl.text != s.dose) _doseCtrl.text = s.dose;

    _syncing = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddReminderBloc, AddReminderState>(
      listenWhen: (p, c) =>
          p.status != c.status || p.errorMessage != c.errorMessage,
      listener: (context, state) {
        if (state.status == AddReminderStatus.failure) {
          final msg = state.errorMessage ?? 'Greška.';
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg)));
        }

        if (state.status == AddReminderStatus.success) {
          Navigator.pop(context, true); // signal da je spremljeno
        }
      },
      child: BlocBuilder<AddReminderBloc, AddReminderState>(
        buildWhen: (p, c) =>
            p.name != c.name ||
            p.dose != c.dose ||
            p.time != c.time ||
            p.status != c.status ||
            p.date != c.date,
        builder: (context, state) {
          // osiguraj da su controlleri usklađeni kad BLoC drži početne vrijednosti
          _syncControllersFromState(state);

          final saving = state.status == AddReminderStatus.saving;

          return Scaffold(
            backgroundColor: AppColors.bgLight,
            appBar: AppBar(
              title: const Text('Dodaj podsjetnik'),
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Naziv
                    TextField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Naziv lijeka',
                        hintText: 'npr. Brufen 400 mg',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Doza
                    TextField(
                      controller: _doseCtrl,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Količina / doza',
                        hintText: 'npr. 1 tableta',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Vrijeme
                    TimePickerTile(
                      title: 'Vrijeme',
                      time: state.time,
                      onPick: (_) => _pickTime(context, state.time),
                    ),

                    const Spacer(),

                    // Spremi
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: saving
                            ? null
                            : () => context
                                .read<AddReminderBloc>()
                                .add(const AddReminderSavePressed()),
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.check),
                        label: Text(saving ? 'Spremam...' : 'Spremi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
