import 'package:flutter/material.dart';
import 'models/drug_iso.dart';
import 'models/medication_schedule.dart';
import 'screens/add_medication_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/iso_catalog_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const MedicareApp());
}

class MedicareApp extends StatelessWidget {
  const MedicareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MEDICARE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final _storage = StorageService();
  bool _loading = true;
  bool _loggedIn = false;
  int _tabIndex = 0;

  UserProfile _user = const UserProfile(name: 'Siti Nurhaliza', email: 'siti@email.com');
  List<MedicationSchedule> _schedules = [];
  List<MedicationLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final logged = await _storage.isLoggedIn();
    final user = await _storage.loadUser();
    final schedules = await _storage.loadSchedules();
    final logs = await _storage.loadLogs();

    await NotificationService.instance.syncAllSchedules(schedules, user.notificationsEnabled);

    if (!mounted) return;
    setState(() {
      _loggedIn = logged;
      _user = user;
      _schedules = schedules;
      _logs = logs;
      _loading = false;
    });
  }

  Future<void> _handleAuth(UserProfile profile) async {
    await _storage.saveUser(profile);
    await _storage.setLoggedIn(true);
    await NotificationService.instance.syncAllSchedules(_schedules, profile.notificationsEnabled);
    setState(() {
      _user = profile;
      _loggedIn = true;
      _tabIndex = 0;
    });
  }

  Future<void> _openAddMedication([DrugIso? preselected]) async {
    final created = await Navigator.push<MedicationSchedule>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(
          existingSchedules: _schedules,
          preselectedDrug: preselected,
        ),
      ),
    );
    if (created != null) {
      final updated = [..._schedules, created];
      await _storage.saveSchedules(updated);
      await NotificationService.instance.syncAllSchedules(updated, _user.notificationsEnabled);
      setState(() {
        _schedules = updated;
        _tabIndex = 0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Jadwal ${created.name} tersimpan & alarm diaktifkan.')),
        );
      }
    }
  }

  Future<void> _toggleTaken(MedicationSchedule med, String time, bool taken) async {
    final todayKey = StorageService.formatDateKey(DateTime.now());
    final now = DateTime.now();
    final nowStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final updated = List<MedicationLog>.from(_logs);
    final idx = updated.indexWhere(
      (l) => l.dateKey == todayKey && l.medicationId == med.id && l.scheduledTime == time,
    );

    final entry = MedicationLog(
      id: 'log_${todayKey}_${med.id}_$time',
      medicationId: med.id,
      medicationName: med.name,
      dateKey: todayKey,
      scheduledTime: time,
      taken: taken,
      takenAt: taken ? nowStr : null,
    );

    if (idx >= 0) {
      updated[idx] = entry;
    } else {
      updated.add(entry);
    }

    await _storage.saveLogs(updated);
    setState(() => _logs = updated);
  }

  Future<void> _deleteSchedule(MedicationSchedule med) async {
    final updated = _schedules.where((s) => s.id != med.id).toList();
    await _storage.saveSchedules(updated);
    await NotificationService.instance.syncAllSchedules(updated, _user.notificationsEnabled);
    setState(() => _schedules = updated);
  }

  Future<void> _updateUser(UserProfile updated) async {
    await _storage.saveUser(updated);
    await NotificationService.instance.syncAllSchedules(_schedules, updated.notificationsEnabled);
    setState(() => _user = updated);
  }

  Future<void> _resetDemo() async {
    await _storage.resetAllToDemo();
    final schedules = await _storage.loadSchedules();
    final logs = await _storage.loadLogs();
    await NotificationService.instance.syncAllSchedules(schedules, _user.notificationsEnabled);
    setState(() {
      _schedules = schedules;
      _logs = logs;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data demo berhasil dikembalikan.')),
      );
    }
  }

  Future<void> _logout() async {
    await _storage.setLoggedIn(false);
    setState(() => _loggedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_loggedIn) {
      return WelcomeScreen(onAuthenticated: _handleAuth);
    }

    final pages = [
      HomeScreen(
        user: _user,
        schedules: _schedules,
        logs: _logs,
        onAddPressed: () => _openAddMedication(),
        onToggleTaken: _toggleTaken,
        onDeleteSchedule: _deleteSchedule,
      ),
      IsoCatalogScreen(
        onAddDrugToSchedule: (drug) => _openAddMedication(drug),
      ),
      HistoryScreen(logs: _logs),
      ProfileScreen(
        user: _user,
        onUpdateUser: _updateUser,
        onResetDemo: _resetDemo,
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openAddMedication(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Obat', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primarySoft,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: AppColors.primary),
            label: 'Katalog ISO',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.primary),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
