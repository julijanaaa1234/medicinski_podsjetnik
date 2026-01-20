import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';
import '../../core/routing/app_routes.dart';

class DayDetailsScreen extends StatefulWidget {
  final DateTime date;
  const DayDetailsScreen({super.key, required this.date});

  @override
  State<DayDetailsScreen> createState() => _DayDetailsScreenState();
}

class _DayDetailsScreenState extends State<DayDetailsScreen> {
  late DateTime _date;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _date = DateTime(widget.date.year, widget.date.month, widget.date.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    _items = await StorageService().therapyForDateAsync(_date);
    if (!mounted) return;
    setState(() {});
  }

  String _formatDateHR(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}.';
  }

  Future<void> _setStatus(int index, String status) async {
    await StorageService().updateTherapyItemStatus(
      date: _date,
      index: index,
      status: status,
    );
    await StorageService().updateFlamesForDate(_date);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final completion = StorageService().therapyCompletionForDate(_date);

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detalji dana'),
            Text(
              _formatDateHR(_date),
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
            tooltip: 'Dodaj',
            onPressed: () async {
              final changed = await Navigator.pushNamed(
                context,
                AppRoutes.addReminder,
                arguments: _date,
              );
              if (changed == true) await _load();
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Padding(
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
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _completionText(completion),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      final changed = await Navigator.pushNamed(
                        context,
                        AppRoutes.therapy,
                        arguments: _date,
                      );
                      if (changed == true) await _load();
                    },
                    child: const Text('Moja terapija'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Nema terapije za ovaj dan.'))
                  : ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final e = _items[i];
                        final time = (e['time'] ?? '').toString();
                        final name = (e['name'] ?? '').toString();
                        final dose = (e['dose'] ?? '').toString();
                        final status = (e['status'] ?? 'notTaken').toString();

                        return Container(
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F3F5),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      time.isEmpty ? '--:--' : time,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          dose,
                                          style: TextStyle(
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusBg(status),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      _statusLabel(status),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          _setStatus(i, 'notTaken'),
                                      child: const Text('Nije uzeto'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () => _setStatus(i, 'taken'),
                                      child: const Text('Uzeto'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _setStatus(i, 'skipped'),
                                      child: const Text('Preskoči'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _completionText(TherapyCompletion c) {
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
}
