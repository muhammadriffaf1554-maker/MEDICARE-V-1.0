import '../data/iso_drug_database.dart';
import '../models/medication_schedule.dart';

enum SafetyLevel { safe, warning, danger }

class DoseValidationResult {
  final SafetyLevel level;
  final double existingDailyDose;
  final double candidateDailyDose;
  final double combinedDailyDose;
  final double maxDailyDose;
  final String unit;
  final double percentage;
  final bool hasDuplication;
  final List<String> duplicatedNames;
  final List<String> intervalWarnings;
  final List<String> interactionWarnings;
  final int? suggestedSafeFreq;

  const DoseValidationResult({
    required this.level,
    required this.existingDailyDose,
    required this.candidateDailyDose,
    required this.combinedDailyDose,
    required this.maxDailyDose,
    required this.unit,
    required this.percentage,
    required this.hasDuplication,
    required this.duplicatedNames,
    required this.intervalWarnings,
    required this.interactionWarnings,
    this.suggestedSafeFreq,
  });
}

class DoseValidator {
  static int _timeToMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  static DoseValidationResult validate({
    required String activeIngredient,
    required String drugClass,
    required double strength,
    required String unit,
    required double doseCount,
    required List<String> times,
    required double maxDailyDose,
    required int minIntervalHours,
    required List<MedicationSchedule> existingSchedules,
    String? excludeScheduleId,
  }) {
    final candidateDaily = strength * doseCount * times.length;
    double existingDaily = 0;
    final duplicatedNames = <String>[];

    final activeList = existingSchedules
        .where((s) => s.isActive && s.id != excludeScheduleId)
        .toList();

    for (final s in activeList) {
      if (s.activeIngredient.toLowerCase() == activeIngredient.toLowerCase()) {
        existingDaily += s.totalDailyAmount;
        duplicatedNames.add(s.name);
      }
    }

    final combined = existingDaily + candidateDaily;
    final pct = maxDailyDose > 0 ? (combined / maxDailyDose) * 100.0 : 0.0;

    final intervalWarnings = <String>[];
    if (times.length > 1 && minIntervalHours > 0) {
      final sortedMins = times.map(_timeToMinutes).toList()..sort();
      for (int i = 0; i < sortedMins.length - 1; i++) {
        final diffHours = (sortedMins[i + 1] - sortedMins[i]) / 60.0;
        if (diffHours < minIntervalHours) {
          intervalWarnings.add(
            'Jarak antar jadwal terlalu rapat (${diffHours.toStringAsFixed(1)} jam). Standar ISO menyarankan minimal $minIntervalHours jam.',
          );
          break;
        }
      }
    }

    final interactionWarnings = <String>[];
    for (final existing in activeList) {
      for (final rule in IsoDrugDatabase.interactions) {
        final matchForward = (_matches(activeIngredient, drugClass, rule.targetA) &&
            _matches(existing.activeIngredient, existing.drugClass, rule.targetB));
        final matchReverse = (_matches(activeIngredient, drugClass, rule.targetB) &&
            _matches(existing.activeIngredient, existing.drugClass, rule.targetA));

        if (matchForward || matchReverse) {
          final msg = '[${rule.severity}] ${existing.name}: ${rule.message}';
          if (!interactionWarnings.contains(msg)) {
            interactionWarnings.add(msg);
          }
        }
      }
    }

    SafetyLevel level = SafetyLevel.safe;
    if (pct > 100.0) {
      level = SafetyLevel.danger;
    } else if (pct >= 75.0 ||
        duplicatedNames.isNotEmpty ||
        intervalWarnings.isNotEmpty ||
        interactionWarnings.isNotEmpty) {
      level = SafetyLevel.warning;
    }

    int? safeFreq;
    if (pct > 100.0 && strength * doseCount > 0) {
      final remaining = (maxDailyDose - existingDaily).clamp(0.0, maxDailyDose);
      safeFreq = (remaining / (strength * doseCount)).floor();
      if (safeFreq < 1) safeFreq = 1;
    }

    return DoseValidationResult(
      level: level,
      existingDailyDose: existingDaily,
      candidateDailyDose: candidateDaily,
      combinedDailyDose: combined,
      maxDailyDose: maxDailyDose,
      unit: unit,
      percentage: pct,
      hasDuplication: duplicatedNames.isNotEmpty,
      duplicatedNames: duplicatedNames,
      intervalWarnings: intervalWarnings,
      interactionWarnings: interactionWarnings,
      suggestedSafeFreq: safeFreq,
    );
  }

  static bool _matches(String ingredient, String drugClass, String target) {
    final t = target.toLowerCase();
    return ingredient.toLowerCase() == t || drugClass.toLowerCase() == t;
  }

  static List<String> evaluateActiveRegimenAlerts(List<MedicationSchedule> schedules) {
    final alerts = <String>[];
    final active = schedules.where((s) => s.isActive).toList();

    final totals = <String, double>{};
    final maxMap = <String, double>{};
    final unitMap = <String, String>{};
    final counts = <String, int>{};

    for (final s in active) {
      final key = s.activeIngredient;
      totals[key] = (totals[key] ?? 0) + s.totalDailyAmount;
      maxMap[key] = s.maxDailyDose;
      unitMap[key] = s.unit;
      counts[key] = (counts[key] ?? 0) + 1;
    }

    for (final key in totals.keys) {
      final total = totals[key]!;
      final maxD = maxMap[key]!;
      final u = unitMap[key]!;
      if (total > maxD) {
        alerts.add('OVERDOSIS ISO: Total $key (${total.toInt()} $u/hari) melebihi batas maksimal ${maxD.toInt()} $u/hari!');
      } else if ((counts[key] ?? 0) > 1) {
        alerts.add('Duplikasi zat aktif $key pada ${counts[key]} jadwal berbeda (Total ${total.toInt()}/${maxD.toInt()} $u/hari).');
      }
    }

    for (int i = 0; i < active.length; i++) {
      for (int j = i + 1; j < active.length; j++) {
        final a = active[i];
        final b = active[j];
        for (final rule in IsoDrugDatabase.interactions) {
          final m1 = _matches(a.activeIngredient, a.drugClass, rule.targetA) &&
              _matches(b.activeIngredient, b.drugClass, rule.targetB);
          final m2 = _matches(a.activeIngredient, a.drugClass, rule.targetB) &&
              _matches(b.activeIngredient, b.drugClass, rule.targetA);
          if (m1 || m2) {
            final msg = 'Interaksi (${rule.severity}): ${a.name} + ${b.name}';
            if (!alerts.contains(msg)) alerts.add(msg);
          }
        }
      }
    }
    return alerts;
  }
}
