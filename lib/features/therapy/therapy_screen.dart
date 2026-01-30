import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/colors.dart';
import '../../core/routing/app_routes.dart';
import '../../core/storage/storage_service.dart';

import 'bloc/therapy_bloc.dart';
import 'bloc/therapy_event.dart';
import 'bloc/therapy_state.dart';

class TherapyScreen extends StatelessWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final initialDate = DateTime.now();

    return BlocProvider(
      create: (_) =>
          TherapyBloc(StorageService(), initialDate)..add(TherapyOpened(initialDate)),
      child: const _TherapyView(),
    );
  }
}

class _TherapyView extends StatefulWidget {
  const _TherapyView();

  @override
  State<_TherapyView> createState() => _TherapyViewState();
}

class _TherapyViewState extends State<_TherapyView> {
  String _formatDateHR(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}.';
  }

  String _completionLabel(TherapyCompletion c) {
    switch (c) {
      case TherapyCompletion.complete:
        return 'Terapija u potpunosti uzeta';
      case TherapyCompletion.partial:
        return 'Terapija djelomiÄno uzeta';
      case TherapyCompletion.missed:
        return 'Terapija nije uzeta';
      case TherapyCompletion.skipped:
        return 'Terapija preskoÄena';
      case TherapyCompletion.none:
        return 'Nema terapije';
    }
  }

  Color _completionBg(TherapyCompletion c) {
    switch (c) {
      case TherapyCompletion.complete:
        return const Color(0xFFE9F7EF);
      case TherapyCompletion.partial:
        return const Color(0xFFFFF4E5);
      case TherapyCompletion.missed:
        return const Color(0xFFFFECEC);
      case TherapyCompletion.skipped:
        return const Color(0xFFF1F3F5);
      case TherapyCompletion.none:
        return Colors.white;
    }
  }

  Future<void> _openDeleteFlow({
    required BuildContext context,
    required DateTime date,
    required int index,
  }) async {
    // 1) BottomSheet: IzbriÅ¡i / Odustani
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Opcije podsjetnika',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('IzbriÅ¡i'),
                subtitle: const Text('BriÅ¡e podsjetnik i gasi obavijesti'),
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Odustani'),
                onTap: () => Navigator.pop(ctx, 'cancel'),
              ),
            ],
          ),
        ),
      ),
    );

    if (action != 'delete') return;

    // 2) Confirm dialog (tvoj tekst)
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Jeste li sigurni?'),
        content: const Text(
          'Jeste li sigurni da Å¾elite izbrisati ovu terapiju?\n\n'
          'Ako izbriÅ¡ete, neÄ‡ete viÅ¡e dobivati obavijesti za uzimanje.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('IzbriÅ¡i'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    context.read<TherapyBloc>().add(
          TherapyDeleteConfirmed(date: date, index: index),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TherapyBloc, TherapyState>(
      listenWhen: (p, n) => p.message != n.message && n.message != null,
      listener: (context, state) {
        final msg = state.message;
        if (msg == null) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
        // oÄisti message (da se ne ponavlja)
        context.read<TherapyBloc>().add(TherapyReloadRequested(state.date));
      },
      builder: (context, state) {
        final completion = state.completion;

        return Scaffold(
          backgroundColor: AppColors.bgLight,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Moja terapija'),
                Text(
                  _formatDateHR(state.date),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            actions: [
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
                        .read<TherapyBloc>()
                        .add(TherapyReloadRequested(state.date));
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
                      // Status kartica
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _completionBg(completion),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                _completionLabel(completion),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              state.total == 0
                                  ? 'Za ovaj dan nema podsjetnika.'
                                  : 'Uzeo si ${state.taken} od ${state.total} za ovaj dan.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: state.items.isEmpty
                            ? const _EmptyState()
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

                                  return _TherapyItemCard(
                                    time: time,
                                    name: name,
                                    dose: dose,
                                    status: status,
                                    onTaken: () =>
                                        context.read<TherapyBloc>().add(
                                              TherapyStatusChanged(
                                                date: state.date,
                                                index: i,
                                                status: 'taken',
                                              ),
                                            ),
                                    onNotTaken: () =>
                                        context.read<TherapyBloc>().add(
                                              TherapyStatusChanged(
                                                date: state.date,
                                                index: i,
                                                status: 'notTaken',
                                              ),
                                            ),
                                    onSkipped: () =>
                                        context.read<TherapyBloc>().add(
                                              TherapyStatusChanged(
                                                date: state.date,
                                                index: i,
                                                status: 'skipped',
                                              ),
                                            ),
                                    onLongPressDelete: () => _openDeleteFlow(
                                      context: context,
                                      date: state.date,
                                      index: i,
                                    ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'Nema terapije za odabrani dan.',
          style: TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TherapyItemCard extends StatelessWidget {
  final String time;
  final String name;
  final String dose;
  final String status;

  final VoidCallback onTaken;
  final VoidCallback onNotTaken;
  final VoidCallback onSkipped;
  final VoidCallback onLongPressDelete;

  const _TherapyItemCard({
    required this.time,
    required this.name,
    required this.dose,
    required this.status,
    required this.onTaken,
    required this.onNotTaken,
    required this.onSkipped,
    required this.onLongPressDelete,
  });

  String _statusLabel(String s) {
    switch (s) {
      case 'taken':
        return 'Uzeto';
      case 'skipped':
        return 'PreskoÄeno';
      default:
        return 'Nije uzeto';
    }
  }

  Color _statusBg(String s) {
    switch (s) {
      case 'taken':
        return const Color(0xFFE9F7EF);
      case 'skipped':
        return const Color(0xFFF1F3F5);
      default:
        return const Color(0xFFFFECEC);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTaken = status == 'taken';

    return InkWell(
      onLongPress: onLongPressDelete,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: isTaken ? 0.55 : 1.0, // âœ… fade-out kad je uzeto
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text(dose,
                            style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _statusBg(status),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onNotTaken,
                      child: const Text('Nije uzeto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: onTaken,
                      child: const Text('Uzeto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onSkipped,
                      child: const Text('PreskoÄi'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}






