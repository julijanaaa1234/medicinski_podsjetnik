import 'package:flutter/material.dart';
import '../../core/storage/storage_service.dart';

class DayDetailsScreen extends StatefulWidget {
  final DateTime date;
  const DayDetailsScreen({super.key, required this.date});

  @override
  State<DayDetailsScreen> createState() => _DayDetailsScreenState();
}

class _DayDetailsScreenState extends State<DayDetailsScreen>
    with WidgetsBindingObserver {
  final _storage = StorageService();
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
  }

  Future<void> _load() async {
    final day = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
    );

    await _storage.ensureDaySeeded(day);

    final list = _storage.therapyForDate(day);

    if (!mounted) return;
    setState(() {
      _items = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.date;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Terapija ${d.day}.${d.month}.${d.year}.',
        ),
      ),
      body: _items.isEmpty
          ? const Center(
              child: Text('Nema terapije za ovaj dan'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final item = _items[i];
                final status = (item['status'] ?? 'notTaken').toString();

                return Card(
                  child: ListTile(
                    leading: _statusIcon(status),
                    title: Text(item['name'] ?? ''),
                    subtitle: Text(
                      '${item['time'] ?? ''}  •  ${item['dose'] ?? ''}',
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _statusIcon(String status) {
    switch (status) {
      case 'taken':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'skipped':
        return const Icon(Icons.cancel, color: Colors.orange);
      default:
        return const Icon(Icons.radio_button_unchecked);
    }
  }
}
