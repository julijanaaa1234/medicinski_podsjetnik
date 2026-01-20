import 'package:flutter/material.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';

import 'widgets/mini_calendar_strip.dart';
import 'widgets/mood_picker.dart'; // mora izvoziti HomeMoodPicker + HomeMoodType
import 'widgets/take_stack_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _takenToday = 0;
  int _totalToday = 0;

  HomeMoodType _mood = HomeMoodType.good;
  String _moodNote = '';

  @override
  void initState() {
    super.initState();
    _loadTodayCounts();
    _loadTodayMood();
  }

  void _loadTodayCounts() {
    final today = DateTime.now();
    setState(() {
      _takenToday = StorageService().takenCountForDate(today);
      _totalToday = StorageService().totalCountForDate(today);
    });
  }

  Future<void> _loadTodayMood() async {
    final today = DateTime.now();
    final saved = StorageService().moodForDate(today);
    if (saved == null) return;

    final label = (saved['label'] ?? '').toString();
    final note = (saved['note'] ?? '').toString();

    setState(() {
      _mood = _labelToMoodType(label) ?? HomeMoodType.good;
      _moodNote = note;
    });
  }

  double _gap(BuildContext context) =>
      MediaQuery.of(context).size.height < 760 ? 10 : 14;

  EdgeInsets _pagePadding(BuildContext context) =>
      EdgeInsets.all(MediaQuery.of(context).size.height < 760 ? 14 : 16);

  bool _isCompact(BuildContext context) {
    final s = MediaQuery.of(context).size;
    return s.height < 760 || s.width < 380;
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _totalToday == 0
        ? 'Za danas nema podsjetnika'
        : 'Uzeo si $_takenToday od $_totalToday danas';

    return Scaffold(
      backgroundColor: AppColors.bgLight,

      // ---------- APP BAR ----------
      appBar: AppBar(
        title: const Text('Bok 👋'),
        actions: [
          IconButton(
            tooltip: 'Vatrice',
            icon: const Text('🔥', style: TextStyle(fontSize: 18)),
            onPressed: () {
              final flames = StorageService().flames;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tvoj broj vatrica: $flames')),
              );
            },
          ),
          IconButton(
            tooltip: 'Postavke',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
          const SizedBox(width: 6),
        ],
      ),

      // ---------- FAB (+ u sredini) ----------
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            AppRoutes.addReminder,
            arguments: DateTime.now(),
          );
          _loadTodayCounts();
        },
        child: const Icon(Icons.add, size: 28),
      ),

      // ---------- BOTTOM BAR ----------
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                tooltip: 'Moja terapija',
                icon: Icon(
                  Icons.medication_outlined, // tablete/kapsule
                  color: AppColors.textMuted,
                ),
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    AppRoutes.therapy,
                    arguments: DateTime.now(),
                  );
                  _loadTodayCounts();
                },
              ),

              const SizedBox(width: 42), // prostor za veliki +

              IconButton(
                tooltip: 'Home',
                icon: Icon(
                  Icons.home_rounded,
                  color: AppColors.primary, // ✅ aktivno istaknuto na Home
                ),
                onPressed: () {
                  // već si na home, ali neka radi i ako dođeš s drugog screena
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.home,
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // ---------- BODY ----------
      body: SafeArea(
        child: SingleChildScrollView(
          padding: _pagePadding(context),
          child: Column(
            children: [
              const MiniCalendarStrip(),

              SizedBox(height: _gap(context)),

              HomeMoodPicker(
                compact: _isCompact(context),
                initial: _mood,
                onChanged: (m) async {
                  setState(() => _mood = m);

                  final ui = _moodToUi(m);
                  await StorageService().saveMoodForDate(
                    date: DateTime.now(),
                    emoji: ui.emoji,
                    label: ui.label,
                    note: _moodNote,
                  );
                },
                onEdit: () => _openMoodEditDialog(context),
              ),

              SizedBox(height: _gap(context)),

              // status kartica
              Container(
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
                        subtitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: const StadiumBorder(), // ✅ pill oblik
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.pushNamed(
                          context,
                          AppRoutes.therapy,
                          arguments: DateTime.now(),
                        );
                        _loadTodayCounts();
                      },
                      child: const Text(
                        'Moja terapija',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: _gap(context)),

              // carousel (za sad prazan – kasnije punimo iz storage-a)
              SizedBox(
                height: MediaQuery.of(context).size.height < 760 ? 165 : 190,
                child: TakeStackCarousel(items: const []),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMoodEditDialog(BuildContext context) async {
    final controller = TextEditingController(text: _moodNote);

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Dnevni zapis'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Kako se osjećaš danas? (opcionalno)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Spremi'),
          ),
        ],
      ),
    );

    if (result == null) return;

    setState(() => _moodNote = result);

    final ui = _moodToUi(_mood);
    await StorageService().saveMoodForDate(
      date: DateTime.now(),
      emoji: ui.emoji,
      label: ui.label,
      note: _moodNote,
    );
  }

  HomeMoodType? _labelToMoodType(String label) {
    switch (label.toLowerCase()) {
      case 'odlično':
        return HomeMoodType.great;
      case 'dobro':
        return HomeMoodType.good;
      case 'ok':
        return HomeMoodType.ok;
      case 'loše':
        return HomeMoodType.bad;
      case 'jako loše':
        return HomeMoodType.awful;
      default:
        return null;
    }
  }

  _MoodUi _moodToUi(HomeMoodType m) {
    switch (m) {
      case HomeMoodType.great:
        return const _MoodUi('😄', 'Odlično');
      case HomeMoodType.good:
        return const _MoodUi('😊', 'Dobro');
      case HomeMoodType.ok:
        return const _MoodUi('😐', 'OK');
      case HomeMoodType.bad:
        return const _MoodUi('😕', 'Loše');
      case HomeMoodType.awful:
        return const _MoodUi('😔', 'Jako loše');
    }
  }
}

class _MoodUi {
  final String emoji;
  final String label;
  const _MoodUi(this.emoji, this.label);
}
