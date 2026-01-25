import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/colors.dart';
import '../../core/routing/app_routes.dart';
import '../../core/storage/storage_service.dart';

import 'bloc/day_details_bloc.dart';
import 'bloc/day_details_event.dart';
import 'bloc/day_details_state.dart';

class DayDetailsScreen extends StatelessWidget {
  final DateTime date;
  const DayDetailsScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DayDetailsBloc(StorageService(), date)..add(DayDetailsOpened(date)),
      child: const _DayDetailsView(),
    );
  }
}

class _DayDetailsView extends StatelessWidget {
  const _DayDetailsView();

  String _formatDateHR(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}.';
  }

  String _label(TherapyCompletion c) {
    switch (c) {
      case TherapyCompletion.complete:
        return 'Terapija u potpunosti uzeta';
      case TherapyCompletion.partial:
        return 'Terapija djelomično uzeta';
      case TherapyCompletion.missed:
        return 'Terapija nije uzeta';
      case TherapyCompletion.skipped:
        return 'Terapija preskočena';
      case TherapyCompletion.none:
        return 'Nema terapije';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DayDetailsBloc, DayDetailsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgLight,
          appBar: AppBar(
            title: Text(_formatDateHR(state.date)),
            actions: [
              IconButton(
                tooltip: 'Otvori Moja terapija',
                icon: const Icon(Icons.medication_outlined),
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    AppRoutes.therapy,
                    arguments: state.date,
                  );
                  if (!context.mounted) return;
                  context
                      .read<DayDetailsBloc>()
                      .add(const DayDetailsReloadRequested());
                },
              ),
              IconButton(
                tooltip: 'Dodaj podsjetnik',
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final res = await Navigator.pushNamed(
                    context,
                    AppRoutes.addReminder,
                    arguments: state.date,
                  );
                  if (!context.mounted) return;
                  if (res == true) {
                    context
                        .read<DayDetailsBloc>()
                        .add(const DayDetailsReloadRequested());
                  }
                },
              ),
            ],
          ),
          body: state.loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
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
                            Text(
                              _label(state.completion),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.total == 0
                                  ? 'Za ovaj dan nema podsjetnika.'
                                  : 'Uzeo si ${state.taken} od ${state.total}.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: state.items.isEmpty
                            ? Center(
                                child: Text(
                                  'Nema unosa za ovaj dan.',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: state.items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, i) {
                                  final e = state.items[i];
                                  final time = (e['time'] ?? '').toString();
                                  final name = (e['name'] ?? '').toString();
                                  final dose = (e['dose'] ?? '').toString();
                                  final status =
                                      (e['status'] ?? 'notTaken').toString();

                                  return _DayItem(
                                    time: time,
                                    name: name,
                                    dose: dose,
                                    status: status,
                                    onDelete: () async {
                                      final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title:
                                              const Text('Izbriši podsjetnik?'),
                                          content: const Text(
                                            'Ovo briše podsjetnik za odabrani dan.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text('Odustani'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text('Izbriši'),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (ok == true && context.mounted) {
                                        context.read<DayDetailsBloc>().add(
                                              DayDetailsDeleteItemRequested(i),
                                            );
                                      }
                                    },
                                  );
                                },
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

class _DayItem extends StatelessWidget {
  final String time;
  final String name;
  final String dose;
  final String status;
  final VoidCallback onDelete;

  const _DayItem({
    required this.time,
    required this.name,
    required this.dose,
    required this.status,
    required this.onDelete,
  });

  String _statusLabel(String s) {
    switch (s) {
      case 'taken':
        return 'Uzeto';
      case 'skipped':
        return 'Preskočeno';
      default:
        return 'Nije uzeto';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTaken = status == 'taken';

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: isTaken ? 0.55 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                time.isEmpty ? '--:--' : time,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(dose, style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _statusLabel(status),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.textMuted,
              ),
            ),
            IconButton(
              tooltip: 'Izbriši',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
