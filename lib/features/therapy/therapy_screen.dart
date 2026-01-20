import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';

class TherapyScreen extends StatefulWidget {
  final DateTime date;
  const TherapyScreen({super.key, required this.date});

  @override
  State<TherapyScreen> createState() => _TherapyScreenState();
}

class _TherapyScreenState extends State<TherapyScreen> {
  late DateTime _date;
  List<Map<String, dynamic>> _items = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // podržava i route argument i konstruktor
    final arg = ModalRoute.of(context)?.settings.arguments;
    final d = (arg is DateTime) ? arg : widget.date;

    _date = DateTime(d.year, d.month, d.day);
    _load();
  }

  void _load() {
    _items = StorageService().therapyForDate(_date);
    setState(() {});
  }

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
        return 'Terapija djelomično uzeta';
      case TherapyCompletion.missed:
        return 'Terapija nije uzeta';
      case TherapyCompletion.skipped:
        return 'Terapija preskočena';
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

  Future<void> _setStatus(int index, String status) async {
    await StorageService().updateTherapyItemStatus(
      date: _date,
      index: index,
      status: status, // 'taken' | 'notTaken' | 'skipped'
    );

    // vatrice po danu
    await StorageService().updateFlamesForToday();

    _load();
  }

  Future<void> _confirmDelete(int index) async {
    if (index < 0 || index >= _items.length) return;

    // 1) skriveni korak (sheet)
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
                title: const Text('Izbriši'),
                subtitle: const Text('Briše podsjetnik i gasi obavijesti'),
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

    // 2) konačna potvrda (tvoja poruka)
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Jeste li sigurni?'),
        content: const Text(
          'Jeste li sigurni da želite izbrisati ovu terapiju?\n\n'
          'Ako izbrišete, nećete više dobivati obavijesti za uzimanje.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Izbriši'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    // brisanje za taj dan
    await StorageService().deleteTherapyItem(date: _date, index: index);

    await StorageService().updateFlamesForToday();
    _load();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Podsjetnik je izbrisan.')));
  }

  @override
  Widget build(BuildContext context) {
    final completion = StorageService().therapyCompletionForDate(_date);

    final total = _items.length;
    final taken = _items
        .where((e) => (e['status'] ?? 'notTaken') == 'taken')
        .length;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Moja terapija'),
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // status kartica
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
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    total == 0
                        ? 'Za ovaj dan nema podsjetnika.'
                        : 'Uzeo si $taken od $total za ovaj dan.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: _items.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final e = _items[i];
                        final time = (e['time'] ?? '').toString();
                        final name = (e['name'] ?? '').toString();
                        final dose = (e['dose'] ?? '').toString();
                        final status = (e['status'] ?? 'notTaken').toString();

                        return _TherapyItemCard(
                          time: time,
                          name: name,
                          dose: dose,
                          status: status,
                          onTaken: () => _setStatus(i, 'taken'),
                          onNotTaken: () => _setStatus(i, 'notTaken'),
                          onSkipped: () => _setStatus(i, 'skipped'),
                          onLongPressDelete: () => _confirmDelete(i),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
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

  @override
  Widget build(BuildContext context) {
    final isTaken = status == 'taken';

    // ✅ InkWell (ostaje) + fade out
    return InkWell(
      onLongPress: onLongPressDelete,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: isTaken ? 0.55 : 1.0,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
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
                        Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dose,
                          style: TextStyle(color: AppColors.textMuted),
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
                      onPressed: isTaken
                          ? null
                          : onNotTaken, // ✅ disable kad je uzeto
                      child: const Text('Nije uzeto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: isTaken ? null : onTaken,
                      child: const Text('Uzeto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isTaken ? null : onSkipped,
                      child: const Text('Preskoči'),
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
