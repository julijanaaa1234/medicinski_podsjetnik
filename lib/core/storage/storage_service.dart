import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'keys.dart';

enum TherapyCompletion { none, complete, partial, missed, skipped }

class StorageService {
  static final StorageService _instance = StorageService._();
  factory StorageService() => _instance;
  StorageService._();

  late SharedPreferences _prefs;

  // ---------- INIT ----------
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---------- PROFIL ----------
  Future<void> saveUserProfile(String name, int age) async {
    await _prefs.setString(StorageKeys.userName, name);
    await _prefs.setInt(StorageKeys.userAge, age);
  }

  String get userName => _prefs.getString(StorageKeys.userName) ?? 'Korisnik';
  int get userAge => _prefs.getInt(StorageKeys.userAge) ?? 0;

  // ---------- POSTAVKE ----------
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(StorageKeys.themeMode, mode);
  }

  String get themeMode => _prefs.getString(StorageKeys.themeMode) ?? 'system';

  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(StorageKeys.notificationsEnabled, value);
  }

  bool get notificationsEnabled =>
      _prefs.getBool(StorageKeys.notificationsEnabled) ?? true;

  Future<void> setAlarmEnabled(bool value) async {
    await _prefs.setBool(StorageKeys.alarmEnabled, value);
  }

  bool get alarmEnabled => _prefs.getBool(StorageKeys.alarmEnabled) ?? true;

  Future<void> setDocumentationEnabled(bool value) async {
    await _prefs.setBool(StorageKeys.documentationEnabled, value);
  }

  bool get documentationEnabled =>
      _prefs.getBool(StorageKeys.documentationEnabled) ?? true;

  // ---------- VATRICE ----------
  int get flames => _prefs.getInt(StorageKeys.flamesCount) ?? 0;

  bool get _missUsed => _prefs.getBool(StorageKeys.flamesMissUsed) ?? false;

  String? get _awardedDay => _prefs.getString(StorageKeys.flamesAwardedDay);

  String? get _lastCheckedDay =>
      _prefs.getString(StorageKeys.flamesLastCheckedDay);

  Future<void> _setFlames(int v) async =>
      _prefs.setInt(StorageKeys.flamesCount, v);

  Future<void> _setMissUsed(bool v) async =>
      _prefs.setBool(StorageKeys.flamesMissUsed, v);

  Future<void> _setAwardedDay(String dayKey) async =>
      _prefs.setString(StorageKeys.flamesAwardedDay, dayKey);

  Future<void> _setLastCheckedDay(String dayKey) async =>
      _prefs.setString(StorageKeys.flamesLastCheckedDay, dayKey);

  /// Pozovi kad se promijeni status terapije za danas.
  /// Anti-spam: neće resetirati flames zbog refreshova.
  Future<void> updateFlamesForToday() async {
    final today = _dayOnly(DateTime.now());
    final dayKey = _dayKey(today);

    final completion = therapyCompletionForDate(today);
    if (completion == TherapyCompletion.none) return;

    // Ako smo već "obrađivali" danas i nije complete, ne diraj opet
    if (_lastCheckedDay == dayKey && completion != TherapyCompletion.complete) {
      return;
    }
    await _setLastCheckedDay(dayKey);

    if (completion == TherapyCompletion.complete) {
      if (_awardedDay == dayKey) return;
      await _setFlames(flames + 1);
      await _setMissUsed(false);
      await _setAwardedDay(dayKey);
      return;
    }

    // loš dan: partial / missed / skipped
    if (!_missUsed) {
      await _setMissUsed(true); // prvi loš dan ne dira flames
    } else {
      await _setFlames(0); // drugi uzastopni loš dan reset
      await _setMissUsed(true);
    }
  }

  Future<void> updateFlamesForDate(DateTime date) async {
    // trenutno računamo “pravilo” samo po completionu tog dana
    // ali anti-spam logika vrijedi samo za TODAY.
    // Za druge datume: ne diramo lastCheckedDay, samo primijeni pravilo 1x.
    final d = DateTime(date.year, date.month, date.day);
    final dayKey = _dayKey(d);

    final completion = therapyCompletionForDate(d);
    if (completion == TherapyCompletion.none) return;

    if (completion == TherapyCompletion.complete) {
      if (_awardedDay == dayKey) return;
      await _setFlames(flames + 1);
      await _setMissUsed(false);
      await _setAwardedDay(dayKey);
      return;
    }

    // loš dan
    if (!_missUsed) {
      await _setMissUsed(true);
    } else {
      await _setFlames(0);
      await _setMissUsed(true);
    }
  }

  // ---------- MASTER REMINDERS (ponavljaju se svaki dan) ----------
  // Reminder format:
  // { id, time, name, dose, active:true/false, createdAt }
  List<Map<String, dynamic>> get reminders {
    final raw = _prefs.getString(StorageKeys.remindersData);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw) as List);
  }

  Future<void> _saveReminders(List<Map<String, dynamic>> list) async {
    await _prefs.setString(StorageKeys.remindersData, jsonEncode(list));
  }

  /// Dodaje podsjetnik (master). Vraća id.
  Future<String> addReminder({
    required String time, // "HH:mm"
    required String name,
    required String dose,
  }) async {
    final list = reminders;

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    list.add({
      'id': id,
      'time': time,
      'name': name,
      'dose': dose,
      'active': true,
      'createdAt': DateTime.now().toIso8601String(),
    });

    list.sort(
      (a, b) =>
          (a['time'] ?? '').toString().compareTo((b['time'] ?? '').toString()),
    );
    await _saveReminders(list);
    return id;
  }

  Future<void> setReminderActive(String id, bool active) async {
    final list = reminders;
    final idx = list.indexWhere((e) => e['id'] == id);
    if (idx < 0) return;
    list[idx]['active'] = active;
    await _saveReminders(list);
  }

  // ---------- TERAPIJA (po danu) ----------
  // Day therapy item format:
  // { reminderId, time, name, dose, status }
  // status: 'taken' | 'notTaken' | 'skipped'
  Map<String, dynamic> get therapyByDay {
    final raw = _prefs.getString(StorageKeys.therapyData);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw));
  }

  Future<void> _saveTherapyByDay(Map<String, dynamic> all) async {
    await _prefs.setString(StorageKeys.therapyData, jsonEncode(all));
  }

  List<Map<String, dynamic>> therapyForDate(DateTime date) {
    final d = _dayOnly(date);
    final key = _dayKey(d);
    final all = therapyByDay;
    final v = all[key];
    if (v == null) return [];
    return List<Map<String, dynamic>>.from(v as List);
  }

  /// Async varijanta (ako ti UI to traži)
  Future<List<Map<String, dynamic>>> therapyForDateAsync(DateTime date) async {
    return therapyForDate(date);
  }

  Future<void> saveTherapyForDate(
    DateTime date,
    List<Map<String, dynamic>> items,
  ) async {
    final d = _dayOnly(date);
    final key = _dayKey(d);
    final all = therapyByDay;
    all[key] = items;
    await _saveTherapyByDay(all);
  }

  /// Napravi da dan ima stavke prema master reminders.
  /// Pozovi kad otvoriš screen za dan (therapy/day details/calendar tap).
  Future<void> ensureDaySeeded(DateTime date) async {
    final d = _dayOnly(date);
    final key = _dayKey(d);

    final all = therapyByDay;
    if (all.containsKey(key)) return; // već postoji evidencija za taj dan

    final seeded = _seedFromReminders();
    if (seeded.isEmpty) return; // nema reminders -> nema ni dana

    all[key] = seeded;
    await _saveTherapyByDay(all);
  }

  List<Map<String, dynamic>> _seedFromReminders() {
    final master = reminders
        .where((r) => (r['active'] ?? true) == true)
        .toList();
    if (master.isEmpty) return [];

    master.sort(
      (a, b) =>
          (a['time'] ?? '').toString().compareTo((b['time'] ?? '').toString()),
    );

    return master.map((r) {
      return <String, dynamic>{
        'reminderId': r['id'],
        'time': (r['time'] ?? '').toString(),
        'name': (r['name'] ?? '').toString(),
        'dose': (r['dose'] ?? '').toString(),
        'status': 'notTaken',
      };
    }).toList();
  }

  Future<void> updateTherapyItemStatus({
    required DateTime date,
    required int index,
    required String status,
  }) async {
    final d = _dayOnly(date);
    final list = therapyForDate(d);
    if (index < 0 || index >= list.length) return;

    list[index]['status'] = status;
    await saveTherapyForDate(d, list);
  }

  /// Briše stavku SAMO za taj dan (UI može nuditi i ikonu/meni).
  Future<void> deleteTherapyItem({
    required DateTime date,
    required int index,
  }) async {
    final d = _dayOnly(date);
    final key = _dayKey(d);
    final all = therapyByDay;

    final list = therapyForDate(d);
    if (index < 0 || index >= list.length) return;

    list.removeAt(index);

    if (list.isEmpty) {
      all.remove(key);
      await _saveTherapyByDay(all);
    } else {
      all[key] = list;
      await _saveTherapyByDay(all);
    }
  }

  /// Briše podsjetnik TRAJNO:
  /// - uklanja iz master reminders
  /// - uklanja iz svih dana u evidenciji (therapyData)
  Future<void> deleteReminderEverywhere(String reminderId) async {
    // 1) master
    final master = reminders;
    master.removeWhere((e) => e['id'] == reminderId);
    await _saveReminders(master);

    // 2) svi dani
    final all = therapyByDay;
    final keys = all.keys.toList();

    for (final k in keys) {
      final dayList = List<Map<String, dynamic>>.from(all[k] as List);
      dayList.removeWhere((e) => e['reminderId'] == reminderId);

      if (dayList.isEmpty) {
        all.remove(k);
      } else {
        all[k] = dayList;
      }
    }

    await _saveTherapyByDay(all);
  }

  int takenCountForDate(DateTime date) {
    final list = therapyForDate(date);
    return list.where((e) => (e['status'] ?? 'notTaken') == 'taken').length;
  }

  int totalCountForDate(DateTime date) => therapyForDate(date).length;

  TherapyCompletion therapyCompletionForDate(DateTime date) {
    final list = therapyForDate(date);
    if (list.isEmpty) return TherapyCompletion.none;

    final total = list.length;
    final taken = list
        .where((e) => (e['status'] ?? 'notTaken') == 'taken')
        .length;
    final skipped = list
        .where((e) => (e['status'] ?? 'notTaken') == 'skipped')
        .length;

    if (skipped == total) return TherapyCompletion.skipped;
    if (taken == 0) return TherapyCompletion.missed;
    if (taken == total) return TherapyCompletion.complete;
    return TherapyCompletion.partial;
  }

  // ---------- RASPOLOŽENJE (po danu) ----------
  Future<void> saveMoodForDate({
    required DateTime date,
    required String emoji,
    required String label,
    required String note,
  }) async {
    final key = _dayKey(_dayOnly(date));
    final all = moodsByDay;
    all[key] = {
      'emoji': emoji,
      'label': label,
      'note': note,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await _prefs.setString(StorageKeys.moodData, jsonEncode(all));
  }

  Map<String, dynamic> get moodsByDay {
    final raw = _prefs.getString(StorageKeys.moodData);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw));
  }

  Map<String, dynamic>? moodForDate(DateTime date) {
    final key = _dayKey(_dayOnly(date));
    final all = moodsByDay;
    final v = all[key];
    if (v == null) return null;
    return Map<String, dynamic>.from(v as Map);
  }

  // ---------- HELPERS ----------
  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  String _dayKey(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
