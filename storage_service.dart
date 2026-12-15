import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medication_schedule.dart';

class StorageService {
  static const _keyLoggedIn = 'medicare_v2_logged_in';
  static const _keyUser = 'medicare_v2_user';
  static const _keySchedules = 'medicare_v2_schedules';
  static const _keyLogs = 'medicare_v2_logs';

  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, value);
  }

  Future<UserProfile> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUser);
    if (raw == null) {
      return const UserProfile(name: 'Siti Nurhaliza', email: 'siti@email.com');
    }
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveUser(UserProfile user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  Future<List<MedicationSchedule>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keySchedules);
    if (raw == null) {
      final defaults = _defaultSchedules();
      await saveSchedules(defaults);
      return defaults;
    }
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => MedicationSchedule.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSchedules(List<MedicationSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keySchedules,
      jsonEncode(schedules.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<MedicationLog>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLogs);
    if (raw == null) {
      final defaults = _defaultLogs();
      await saveLogs(defaults);
      return defaults;
    }
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => MedicationLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLogs(List<MedicationLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyLogs,
      jsonEncode(logs.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> resetAllToDemo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySchedules);
    await prefs.remove(_keyLogs);
  }

  List<MedicationSchedule> _defaultSchedules() {
    return const [
      MedicationSchedule(
        id: 'med_demo_1',
        isoDrugId: 'pct_500',
        name: 'Paracetamol 500 mg',
        activeIngredient: 'Paracetamol',
        drugClass: 'Analgesik Non-NSAID',
        golongan: 'obat_bebas',
        strength: 500,
        unit: 'mg',
        doseCount: 1,
        dosageForm: 'Tablet',
        maxDailyDose: 4000,
        minIntervalHours: 4,
        mealRule: 'Sesudah makan',
        mustFinish: false,
        times: ['08:00', '20:00'],
      ),
      MedicationSchedule(
        id: 'med_demo_2',
        isoDrugId: 'vitd_1000',
        name: 'Vitamin D3 1000 IU',
        activeIngredient: 'Cholecalciferol (Vitamin D3)',
        drugClass: 'Vitamin Larut Lemak',
        golongan: 'obat_bebas',
        strength: 1000,
        unit: 'IU',
        doseCount: 1,
        dosageForm: 'Kapsul Lunak',
        maxDailyDose: 4000,
        minIntervalHours: 24,
        mealRule: 'Sesudah makan',
        mustFinish: false,
        times: ['13:00'],
      ),
    ];
  }

  List<MedicationLog> _defaultLogs() {
    final now = DateTime.now();
    final logs = <MedicationLog>[];
    for (int offset = 6; offset >= 1; offset--) {
      final d = now.subtract(Duration(days: offset));
      final dk = formatDateKey(d);
      logs.add(MedicationLog(
        id: 'log_${dk}_1_0800',
        medicationId: 'med_demo_1',
        medicationName: 'Paracetamol 500 mg',
        dateKey: dk,
        scheduledTime: '08:00',
        taken: true,
        takenAt: '08:04',
      ));
      logs.add(MedicationLog(
        id: 'log_${dk}_2_1300',
        medicationId: 'med_demo_2',
        medicationName: 'Vitamin D3 1000 IU',
        dateKey: dk,
        scheduledTime: '13:00',
        taken: offset != 4,
        takenAt: offset != 4 ? '13:10' : null,
      ));
      logs.add(MedicationLog(
        id: 'log_${dk}_1_2000',
        medicationId: 'med_demo_1',
        medicationName: 'Paracetamol 500 mg',
        dateKey: dk,
        scheduledTime: '20:00',
        taken: true,
        takenAt: '20:02',
      ));
    }
    final todayKey = formatDateKey(now);
    logs.add(MedicationLog(
      id: 'log_${todayKey}_1_0800',
      medicationId: 'med_demo_1',
      medicationName: 'Paracetamol 500 mg',
      dateKey: todayKey,
      scheduledTime: '08:00',
      taken: true,
      takenAt: '08:05',
    ));
    return logs;
  }
}
