import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/storage/storage_service.dart';
import '../../core/routing/app_routes.dart';
import '../documentation/documentation_screen.dart';

enum AppThemeMode { light, dark, system }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _themeToString(AppThemeMode m) {
    switch (m) {
      case AppThemeMode.light:
        return 'light';
      case AppThemeMode.dark:
        return 'dark';
      case AppThemeMode.system:
        return 'system';
    }
  }

  bool notificationsEnabled = true;
  bool alarmEnabled = true;
  bool documentationEnabled = true;

  AppThemeMode themeMode = AppThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Postavke')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Profil'),
          _ProfileTile(),
          const SizedBox(height: 16),
          _sectionTitle('Obavijesti'),
          _SwitchTile(
            title: 'Notifikacije',
            subtitle: 'Podsjetnici prije terapije',
            value: notificationsEnabled,
            onChanged: (v) async {
              if (!v && !alarmEnabled) {
                _showAlert(
                  'Nije moguće',
                  'Ne možeš isključiti i notifikacije i alarm.',
                );
                return;
              }
              setState(() => notificationsEnabled = v);
              await StorageService().setNotificationsEnabled(v);
            },
          ),
          _SwitchTile(
            title: 'Alarm',
            subtitle: 'Zvučni podsjetnik za terapiju',
            value: alarmEnabled,
            onChanged: (v) async {
              if (!v && !notificationsEnabled) {
                _showAlert(
                  'Nije moguće',
                  'Ne možeš isključiti i alarm i notifikacije.',
                );
                return;
              }
              setState(() => alarmEnabled = v);
              await StorageService().setAlarmEnabled(v);
            },
          ),
          const SizedBox(height: 16),
          _sectionTitle('Izgled'),
          _ThemeTile(
            value: themeMode,
            onChanged: (m) async {
              setState(() => themeMode = m);
              await StorageService().setThemeMode(_themeToString(m));
            },
          ),
          const SizedBox(height: 16),
          _sectionTitle('Vatrice'),
          const _AccordionTile(
            title: 'Što su vatrice?',
            content: 'Vatrice prate tvoju dosljednost u terapiji. '
                'Svaki dan kada uzmeš cijelu terapiju, broj se povećava. '
                'Ako preskočiš terapiju, broj se resetira.',
          ),
          const SizedBox(height: 16),
          _sectionTitle('Dokumentacija'),
          _SwitchTile(
            title: 'Evidencija terapije',
            subtitle: 'Izrada PDF dokumentacije',
            value: documentationEnabled,
            onChanged: (v) async {
              setState(() => documentationEnabled = v);
              await StorageService().setDocumentationEnabled(v);
            },
          ),
          ListTile(
            title: const Text('Dokumentacija (PDF)'),
            subtitle: const Text('Evidencija terapije i raspoloženja'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, AppRoutes.documentation),
          ),
          const _InfoTile(
            text: 'Dokumentacija nije liječnički nalaz. '
                'Temelji se isključivo na korisnikovim unosima.',
          ),
          const SizedBox(height: 16),
          _sectionTitle('O aplikaciji'),
          const _InfoTile(text: 'Medicinski podsjetnik\nVerzija 1.0.0'),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('U redu'),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withOpacity(0.15),
        child: const Text('A', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      title: const Text('Ana'),
      subtitle: const Text('25 godina'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // kasnije: edit profila
      },
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      subtitle: Text(subtitle),
      activeThumbColor: AppColors.primary,
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final AppThemeMode value;
  final ValueChanged<AppThemeMode> onChanged;

  const _ThemeTile({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tema', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          RadioListTile(
            title: const Text('Svijetla'),
            value: AppThemeMode.light,
            groupValue: value,
            onChanged: (v) => onChanged(v as AppThemeMode),
          ),
          RadioListTile(
            title: const Text('Tamna'),
            value: AppThemeMode.dark,
            groupValue: value,
            onChanged: (v) => onChanged(v as AppThemeMode),
          ),
          RadioListTile(
            title: const Text('Sustav'),
            value: AppThemeMode.system,
            groupValue: value,
            onChanged: (v) => onChanged(v as AppThemeMode),
          ),
        ],
      ),
    );
  }
}

class _AccordionTile extends StatefulWidget {
  final String title;
  final String content;

  const _AccordionTile({required this.title, required this.content});

  @override
  State<_AccordionTile> createState() => _AccordionTileState();
}

class _AccordionTileState extends State<_AccordionTile> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(widget.title),
            trailing: Icon(open ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => open = !open),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.content,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String text;

  const _InfoTile({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}
