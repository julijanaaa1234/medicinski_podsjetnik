import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';

import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'bloc/home_state.dart';

import 'bloc/widgets/mini_calendar_strip.dart';
import 'bloc/widgets/mood_picker.dart';
import 'bloc/widgets/take_stack_carousel.dart';
import '../../core/notifications/notification_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(StorageService())..add(const HomeLoadRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  DateTime _selected = DateTime.now();

  double _gap(BuildContext context) =>
      MediaQuery.of(context).size.height < 760 ? 10 : 14;

  EdgeInsets _pagePadding(BuildContext context) =>
      EdgeInsets.all(MediaQuery.of(context).size.height < 760 ? 14 : 16);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final subtitle = state.totalToday == 0
            ? 'Za danas nema podsjetnika'
            : 'Uzeo si ${state.takenToday} od ${state.totalToday} danas';

        return Scaffold(
          backgroundColor: AppColors.bgLight,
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
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.settings),
              ),
            ],
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppColors.primary,
            onPressed: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.addReminder,
                arguments: DateTime.now(),
              );

              if (!mounted) return;
              context.read<HomeBloc>().add(const HomeLoadRequested());
            },
            child: const Icon(Icons.add, size: 28),
          ),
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
                    icon: const Icon(Icons.medication_outlined),
                    onPressed: () async {
                      await Navigator.pushNamed(
                        context,
                        AppRoutes.therapy,
                        arguments: _selected,
                      );

                      if (!mounted) return;
                      context.read<HomeBloc>().add(const HomeLoadRequested());
                    },
                  ),
                  const SizedBox(width: 40),
                  IconButton(
                    tooltip: 'Napredak',
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.calendar),
                  ),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: _pagePadding(context),
            child: Column(
              children: [
                MiniCalendarStrip(
                  selected: _selected,
                  onSelected: (d) {
                    setState(() => _selected = d);
                    // ako želiš reload za taj dan, pošalji event ovdje
                    // context.read<HomeBloc>().add(const HomeLoadRequested());
                  },
                ),

                SizedBox(height: _gap(context)),

                MoodPicker(
                  compact: MediaQuery.of(context).size.height < 760 ||
                      MediaQuery.of(context).size.width < 380,
                  initial: state.mood,
                  onChanged: (m) {
                    context.read<HomeBloc>().add(HomeMoodChanged(m));
                  },
                  onEdit: () => _openMoodEditDialog(context, state.moodNote),
                ),

                SizedBox(height: _gap(context)),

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
                        onPressed: () async {
                          await Navigator.pushNamed(
                            context,
                            AppRoutes.therapy,
                            arguments: _selected,
                          );

                          if (!mounted) return;
                          context
                              .read<HomeBloc>()
                              .add(const HomeLoadRequested());
                        },
                        child: const Text('Moja terapija'),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: _gap(context)),

                // OVO sad odgovara konstruktoru (taken/total)
                SizedBox(
                  height: 180,
                  child: TakeStackCarousel(
                    taken: state.takenToday,
                    total: state.totalToday,
                  ),
                ),
                ElevatedButton(
                  onPressed: () async => NotificationService().showPlainNow(),
                  child: const Text('PLAIN TEST (odmah)'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final notif = NotificationService();
                    await notif.debugScheduleIn5Seconds();
                  },
                  child: const Text('TEST notifikacija (+5s)'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openMoodEditDialog(
    BuildContext context,
    String initialText,
  ) async {
    final controller = TextEditingController(text: initialText);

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
            onPressed: () => Navigator.pop(context),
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
    if (!mounted) return;

    context.read<HomeBloc>().add(HomeMoodNoteSaved(result));
  }
}
