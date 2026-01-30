import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'keys.dart';

/// Za terapiju (pill) koristimo completion logiku (vatrice, boje u kalendaru itd.)
enum TherapyCompletion { none, complete, partial, missed, skipped }

/// Tip podsjetnika (spremamo kao string u storage)
/// - pill: terapija (ulazi u therapyByDay / completion)
/// - measurement: mjerenje (ne ulazi u therapyByDay; samo notifikacije)
/// - appointment: termin kod doktora (može one-shot ili ponavljajući)
/// - other: ostalo (može one-shot ili ponavljajući)
class ReminderKinds {
  static const pill = 'pill';
  static const measurement = 'measurement';
  static const appointment = 'appointment';
  static const other = 'other';
}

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
  /// Pozovi kad se promijeni status terapije za danas.
  /// Anti-spam: neće resetirati flames zbog refreshova.
  /// Pravilo:
  /// - COMPLETE -> +1 flame (samo 1x po danu), i reset missUsed=false
  /// - PARTIAL/MISSED/SKIPPED:
  ///     - prvi takav dan: missUsed=true (ne dira flames)
  ///     - drugi uzastopni loš dan: flames=0 (i missUsed ostaje true)
  Future<void> updateFlamesForToday() async {
    final today = _dayOnly(DateTime.now());
    final dayKey = _dayKey(today);

    final completion = therapyCompletionForDate(today);
    if (completion == TherapyCompletion.none) return;

    // ✅ Ako smo već obradili ovaj dan i nije COMPLETE, ne diraj opet
    // (sprječava višestruka resetiranja zbog refresh-a)
    if (_lastCheckedDay == dayKey && completion != TherapyCompletion.complete) {
      return;
    }

    await _setLastCheckedDay(dayKey);

    // ✅ Dobar dan: COMPLETE
    if (completion == TherapyCompletion.complete) {
      // +1 samo jednom po danu
      if (_awardedDay == dayKey) return;

      await _setFlames(flames + 1);
      await _setMissUsed(false); // reset “loš dan” streak
      await _setAwardedDay(dayKey);
      return;
    }

    // ❌ Loš dan: PARTIAL / MISSED / SKIPPED
    // Prvi loš dan -> samo označi da je “missUsed” potrošen
    if (!_missUsed) {
      await _setMissUsed(true);
      return;
    }

    // Drugi uzastopni loš dan -> reset flames
    await _setFlames(0);
    await _setMissUsed(true);
  }

  List<Map<String, dynamic>> get reminders {
    final raw = _prefs.getString(StorageKeys.remindersData);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw) as List);
  }

  Future<void> _saveReminders(List<Map<String, dynamic>> list) async {
    await _prefs.setString(StorageKeys.remindersData, jsonEncode(list));
  }

  /// Dodaje podsjetnik (V2). Vraća id.
  ///
  /// Ponavljajući weekly:
  /// - postavi time + weekdays (neprazno)
  /// One-shot:
  /// - postavi oneShotAt (DateTime) i ostavi weekdays prazno
  Future<String> addReminderV2({
    required String name,
    String time = '', // "HH:mm" (za weekly)
    List<int> weekdays = const [], // 1..7 (za weekly)
    required String kind, // use ReminderKinds.*
    DateTime? oneShotAt, // za one-shot
    String dose = '', // pill
    String measurementType = '', // measurement
    String note = '', // napomena (svi)
    bool active = true,
  }) async {
    final list = reminders;

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    list.add({
      'id': id,
      'kind': kind,
      'name': name,
      'time': time,
      'weekdays': weekdays,
      'oneShotAt': oneShotAt?.toIso8601String() ?? '',
      'dose': dose,
      'measurementType': measurementType,
      'note': note,
      'active': active,
      'createdAt': DateTime.now().toIso8601String(),
    });

    // sort: one-shot po datumu (ako postoji), inače po time
    list.sort((a, b) {
      final ao = (a['oneShotAt'] ?? '').toString();
      final bo = (b['oneShotAt'] ?? '').toString();
      if (ao.isNotEmpty && bo.isNotEmpty) return ao.compareTo(bo);
      final at = (a['time'] ?? '').toString();
      final bt = (b['time'] ?? '').toString();
      return at.compareTo(bt);
    });

    await _saveReminders(list);
    return id;
  }

  Future<void> setReminderActive(String id, bool active) async {
    final list = reminders;
    final idx = list.indexWhere((e) => (e['id'] ?? '') == id);
    if (idx < 0) return;
    list[idx]['active'] = active;
    await _saveReminders(list);
  }

  /// Update postojeći reminder (npr. promjena note/frequency/time)
  Future<void> updateReminder(String id, Map<String, dynamic> patch) async {
    final list = reminders;
    final idx = list.indexWhere((e) => (e['id'] ?? '') == id);
    if (idx < 0) return;

    list[idx] = {
      ...list[idx],
      ...patch,
    };

    await _saveReminders(list);
  }

  // ---------- TERAPIJA (po danu) ----------
  //
  // Day therapy item format:
  // { reminderId, time, name, dose, status, note? }
  //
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
  /// VAŽNO: seedamo samo "pill" (terapija) podsjetnike.
  Future<void> ensureDaySeeded(DateTime date) async {
    final d = _dayOnly(date);
    final key = _dayKey(d);

    final all = therapyByDay;
    if (all.containsKey(key)) return; // već postoji evidencija za taj dan

    final seeded = _seedTherapyFromRemindersForDate(d);
    if (seeded.isEmpty) return; // nema pill reminders -> nema ni dana

    all[key] = seeded;
    await _saveTherapyByDay(all);
  }

  List<Map<String, dynamic>> _seedTherapyFromRemindersForDate(DateTime date) {
    final weekday = date.weekday; // 1..7
    final master = reminders.where((r) {
      final active = (r['active'] ?? true) == true;
      if (!active) return false;

      // legacy fallback
      final kind = (r['kind'] ?? ReminderKinds.pill).toString();
      if (kind != ReminderKinds.pill) return false;

      // one-shot pill ne koristimo (pill je logično weekly)
      final oneShotAt = (r['oneShotAt'] ?? '').toString();
      if (oneShotAt.isNotEmpty) return false;

      // weekdays fallback: legacy = everyday
      final wd = _readWeekdays(r);
      if (wd.isEmpty) return true; // tretiraj kao everyday
      return wd.contains(weekday);
    }).toList();

    if (master.isEmpty) return [];

    // sort po vremenu
    master.sort((a, b) =>
        (a['time'] ?? '').toString().compareTo((b['time'] ?? '').toString()));

    return master.map((r) {
      return <String, dynamic>{
        'reminderId': (r['id'] ?? '').toString(),
        'time': (r['time'] ?? '').toString(),
        'name': (r['name'] ?? '').toString(),
        'dose': (r['dose'] ?? '1 tableta').toString(),
        'note': (r['note'] ?? '').toString(),
        'status': 'notTaken',
      };
    }).toList();
  }

  List<int> _readWeekdays(Map<String, dynamic> r) {
    final v = r['weekdays'];
    if (v is List) {
      return v
          .map((e) => int.tryParse(e.toString()) ?? 0)
          .where((x) => x >= 1 && x <= 7)
          .toList();
    }
    return const [];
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
  /// - uklanja iz svih dana u evidenciji (therapyData) ako je pill
  Future<void> deleteReminderEverywhere(String reminderId) async {
    // 1) master
    final master = reminders;
    master.removeWhere((e) => (e['id'] ?? '') == reminderId);
    await _saveReminders(master);

    // 2) svi dani (therapy) -> samo za pill stavke (reminderId)
    final all = therapyByDay;
    final keys = all.keys.toList();

    for (final k in keys) {
      final dayList = List<Map<String, dynamic>>.from(all[k] as List);
      dayList.removeWhere((e) => (e['reminderId'] ?? '') == reminderId);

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
    final d = _dayOnly(date);
    final today = _dayOnly(DateTime.now());

    final list = therapyForDate(d);
    if (list.isEmpty) return TherapyCompletion.none;

    // ✅ KLJUČ: budućnost ne može biti missed/partial/skipped
    if (d.isAfter(today)) return TherapyCompletion.none;

    final total = list.length;
    final taken =
        list.where((e) => (e['status'] ?? 'notTaken') == 'taken').length;
    final skipped =
        list.where((e) => (e['status'] ?? 'notTaken') == 'skipped').length;

    if (skipped == total) return TherapyCompletion.skipped;
    if (taken == 0) return TherapyCompletion.missed;
    if (taken == total) return TherapyCompletion.complete;
    return TherapyCompletion.partial;
  }

  // ---------- KALENDAR HELPERS (appointments / other) ----------
  //
  // Da možeš u Calendaru označiti posebne dane:
  // - repeating (weekdays+time): prikazuje se na svaki taj weekday u tom mjesecu
  // - one-shot (oneShotAt): samo taj dan

  /// Vrati reminder-e određenog tipa koji "padaju" na taj dan.
  List<Map<String, dynamic>> remindersForDate(DateTime date, String kind) {
    final d = _dayOnly(date);
    final key = _dayKey(d);
    final weekday = d.weekday;

    return reminders.where((r) {
      if ((r['active'] ?? true) != true) return false;

      final k = (r['kind'] ?? '').toString();
      if (k.isEmpty) {
        // legacy tretiramo kao pill
        if (kind != ReminderKinds.pill) return false;
      } else if (k != kind) {
        return false;
      }

      final oneShotAt = (r['oneShotAt'] ?? '').toString();
      if (oneShotAt.isNotEmpty) {
        final dt = DateTime.tryParse(oneShotAt);
        if (dt == null) return false;
        return _dayKey(_dayOnly(dt)) == key;
      }

      // weekly
      final wd = _readWeekdays(r);
      if (wd.isEmpty) {
        // fallback: legacy i/ili bez weekdays = everyday
        return true;
      }
      return wd.contains(weekday);
    }).toList();
  }

  List<Map<String, dynamic>> appointmentsForDate(DateTime date) =>
      remindersForDate(date, ReminderKinds.appointment);

  List<Map<String, dynamic>> otherForDate(DateTime date) =>
      remindersForDate(date, ReminderKinds.other);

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

  /*Future<void> markReminderStatusToday({
    required String reminderId,
    required String status, // 'taken' | 'skipped' | 'missed'
  }) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);

    final list = therapyForDate(day);
    final idx = list
        .indexWhere((e) => (e['reminderId'] ?? '').toString() == reminderId);

    if (idx == -1) return;

    final updated = [...list];
    updated[idx] = {
      ...updated[idx],
      'status': status,
    };

    await saveTherapyForDate(day, updated);
  }
*/
  bool _inited = false;

  Future<void> ensureInit() async {
    if (_inited) return;
    await init();
    _inited = true;
  }

  Future<void> setBoolFlag(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  Future<bool> getBoolFlag(String key) async {
    return _prefs.getBool(key) ?? false;
  }

  static const String _preConfirmSeenKey = 'pre_confirm_seen';

  Future<bool> markPreConfirmSeenOnce() async {
    final seen = _prefs.getBool(_preConfirmSeenKey) ?? false;
    if (seen) return false;
    await _prefs.setBool(_preConfirmSeenKey, true);
    return true; // prvi put
  }

  Future<void> setTherapyStatusByReminderId({
    required DateTime date,
    required String reminderId,
    required String status, // 'taken' | 'skipped' | 'notTaken'
  }) async {
    final d = DateTime(date.year, date.month, date.day);

    await ensureDaySeeded(d);

    final items = therapyForDate(d);
    final idx = items.indexWhere(
      (e) => (e['reminderId'] ?? '').toString() == reminderId,
    );
    if (idx < 0) return;

    final updated = [...items];
    updated[idx] = {
      ...updated[idx],
      'status': status,
    };

    await saveTherapyForDate(d, updated);

    // 🔥 vatrice računamo SAMO za danas
    final today = DateTime.now();
    final td = DateTime(today.year, today.month, today.day);
    if (d == td) {
      await updateFlamesForToday();
    }
  }

  Future<void> setTherapyStatusTodayByReminderId({
    required String reminderId,
    required String status, // 'taken' | 'skipped' | 'notTaken'
  }) async {
    await setTherapyStatusByReminderId(
      date: DateTime.now(),
      reminderId: reminderId,
      status: status,
    );
  }
}
