import 'package:flutter/material.dart';
import '../models/medication_schedule.dart';
import '../services/dose_validator.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/adherence_ring.dart';
import '../widgets/bpom_badge.dart';

class _TodaySlot {
  final MedicationSchedule med;
  final String time;
  final bool taken;

  _TodaySlot({required this.med, required this.time, required this.taken});
}

class HomeScreen extends StatelessWidget {
  final UserProfile user;
  final List<MedicationSchedule> schedules;
  final List<MedicationLog> logs;
  final VoidCallback onAddPressed;
  final void Function(MedicationSchedule med, String time, bool taken) onToggleTaken;
  final ValueChanged<MedicationSchedule> onDeleteSchedule;

  const HomeScreen({
    super.key,
    required this.user,
    required this.schedules,
    required this.logs,
    required this.onAddPressed,
    required this.onToggleTaken,
    required this.onDeleteSchedule,
  });

  double _weeklyAdherence() {
    final now = DateTime.now();
    final recent = logs.where((l) {
      final dt = DateTime.tryParse(l.dateKey);
      if (dt == null) return false;
      return now.difference(dt).inDays <= 7;
    }).toList();
    if (recent.isEmpty) return 100.0;
    final taken = recent.where((l) => l.taken).length;
    return (taken / recent.length) * 100.0;
  }

  void _showReminderModal(BuildContext context, MedicationSchedule med, String time) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Pengingat Minum Obat',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Sekarang waktunya minum ${med.name} (Jadwal $time)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              med.doseSummary,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                onToggleTaken(med, time, true);
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Sudah Diminum'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                await NotificationService.instance.scheduleSnooze15Min(med);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengingat ditunda 15 menit.')),
                  );
                }
              },
              icon: const Icon(Icons.snooze_rounded),
              label: const Text('Tunda 15 Menit (Snooze)'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayKey = StorageService.formatDateKey(DateTime.now());
    final alerts = DoseValidator.evaluateActiveRegimenAlerts(schedules);
    final weeklyPct = _weeklyAdherence();

    // Build chronological today's slots
    final slots = <_TodaySlot>[];
    for (final med in schedules.where((s) => s.isActive)) {
      for (final t in med.times) {
        final match = logs.where(
          (l) => l.dateKey == todayKey && l.medicationId == med.id && l.scheduledTime == t,
        );
        final isTaken = match.isNotEmpty && match.first.taken;
        slots.add(_TodaySlot(med: med, time: t, taken: isTaken));
      }
    }
    slots.sort((a, b) => a.time.compareTo(b.time));

    final firstName = user.name.trim().split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    firstName.isNotEmpty ? firstName[0].toUpperCase() : 'M',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $firstName!',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Semangat menjalani pengobatan hari ini',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Simulasi Pengingat',
                  onPressed: () {
                    if (slots.isNotEmpty) {
                      final next = slots.firstWhere((s) => !s.taken, orElse: () => slots.first);
                      _showReminderModal(context, next.med, next.time);
                    }
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.notifications_outlined, color: AppColors.primary, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero Adherence Card (Redesigned v2.0)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(65),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'KEPATUHAN MINGGU INI',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${slots.where((s) => s.taken).length}/${slots.length} Dosis Hari Ini',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Semua dosis terverifikasi standar ISO Indonesia.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AdherenceRing(
                    percentage: weeklyPct,
                    size: 86,
                    strokeWidth: 9,
                    activeColor: const Color(0xFF34D399),
                    trackColor: Colors.white.withAlpha(55),
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Smart ISO Safety Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: alerts.isEmpty ? AppColors.safeBg : AppColors.dangerBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (alerts.isEmpty ? AppColors.safe : AppColors.danger).withAlpha(90),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    alerts.isEmpty ? Icons.verified_user_rounded : Icons.gpp_maybe_rounded,
                    color: alerts.isEmpty ? AppColors.safe : AppColors.danger,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alerts.isEmpty
                              ? 'Keamanan Dosis ISO: Aman'
                              : 'Peringatan Klinis ISO (${alerts.length})',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: alerts.isEmpty ? AppColors.safe : AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (alerts.isEmpty)
                          const Text(
                            'Tidak ada overdosis, duplikasi zat aktif, maupun interaksi obat pada jadwal aktif Anda.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          )
                        else
                          ...alerts.map((a) => Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  '• $a',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Obat Hari Ini',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  onPressed: onAddPressed,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (slots.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.medication_outlined, size: 42, color: AppColors.textSecondary),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada jadwal obat aktif',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tekan tombol + di bawah untuk menambah obat dari Katalog ISO.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ...slots.map((slot) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: slot.taken ? AppColors.safe.withAlpha(110) : AppColors.border,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    onTap: () => _showReminderModal(context, slot.med, slot.time),
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Hapus Jadwal Obat?'),
                          content: Text('Hapus "${slot.med.name}" dari jadwal harian Anda?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                onDeleteSchedule(slot.med);
                              },
                              child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
                            ),
                          ],
                        ),
                      );
                    },
                    leading: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BpomBadge(golongan: slot.med.golongan, size: 22),
                      ],
                    ),
                    title: Text(
                      slot.med.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        decoration: slot.taken ? TextDecoration.lineThrough : null,
                        color: slot.taken ? AppColors.textSecondary : AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        slot.med.doseSummary,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            slot.time,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => onToggleTaken(slot.med, slot.time, !slot.taken),
                          borderRadius: BorderRadius.circular(20),
                          child: Icon(
                            slot.taken
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: slot.taken ? AppColors.safe : AppColors.textSecondary,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
