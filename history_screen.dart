import 'package:flutter/material.dart';
import '../models/medication_schedule.dart';
import '../theme/app_theme.dart';
import '../widgets/adherence_ring.dart';

class HistoryScreen extends StatefulWidget {
  final List<MedicationLog> logs;

  const HistoryScreen({super.key, required this.logs});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'Minggu Ini';

  List<MedicationLog> _filteredLogs() {
    final now = DateTime.now();
    return widget.logs.where((log) {
      if (_filter == 'Semua') return true;
      final dt = DateTime.tryParse(log.dateKey);
      if (dt == null) return true;
      final diff = now.difference(dt).inDays;
      if (_filter == 'Minggu Ini') return diff <= 7;
      return diff <= 30;
    }).toList()
      ..sort((a, b) => '${b.dateKey} ${b.scheduledTime}'.compareTo('${a.dateKey} ${a.scheduledTime}'));
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredLogs();
    final takenCount = list.where((l) => l.taken).length;
    final pct = list.isEmpty ? 100.0 : (takenCount / list.length) * 100.0;

    final String grade;
    final Color gradeColor;
    if (pct >= 85) {
      grade = 'Sangat Baik';
      gradeColor = AppColors.safe;
    } else if (pct >= 65) {
      grade = 'Cukup Baik';
      gradeColor = AppColors.warning;
    } else {
      grade = 'Perlu Ditingkatkan';
      gradeColor = AppColors.danger;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penggunaan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        children: [
          Row(
            children: ['Minggu Ini', 'Bulan Ini', 'Semua'].map((tab) {
              final active = _filter == tab;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text(tab)),
                    selected: active,
                    onSelected: (_) => setState(() => _filter = tab),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                AdherenceRing(
                  percentage: pct,
                  size: 112,
                  strokeWidth: 12,
                  activeColor: gradeColor,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tingkat Kepatuhan',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: gradeColor.withAlpha(28),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          grade,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: gradeColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$takenCount dari ${list.length} jadwal diminum tepat waktu.',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Detail Log Konsumsi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Belum ada catatan konsumsi pada rentang ini.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...list.map((log) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      log.taken ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: log.taken ? AppColors.safe : AppColors.danger,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log.medicationName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${log.dateKey} • Jadwal ${log.scheduledTime}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      log.taken ? 'Diminum' : 'Terlewat',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: log.taken ? AppColors.safe : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
