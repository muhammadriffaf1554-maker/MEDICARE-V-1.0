class MedicationSchedule {
  final String id;
  final String? isoDrugId;
  final String name;
  final String activeIngredient;
  final String drugClass;
  final String golongan;
  final double strength;
  final String unit;
  final double doseCount;
  final String dosageForm;
  final double maxDailyDose;
  final int minIntervalHours;
  final String mealRule;
  final bool mustFinish;
  final List<String> times;
  final bool isActive;

  const MedicationSchedule({
    required this.id,
    this.isoDrugId,
    required this.name,
    required this.activeIngredient,
    required this.drugClass,
    required this.golongan,
    required this.strength,
    required this.unit,
    required this.doseCount,
    required this.dosageForm,
    required this.maxDailyDose,
    required this.minIntervalHours,
    required this.mealRule,
    required this.mustFinish,
    required this.times,
    this.isActive = true,
  });

  double get singleDoseAmount => strength * doseCount;
  double get totalDailyAmount => singleDoseAmount * times.length;

  String get doseSummary {
    final countStr = doseCount == doseCount.roundToDouble()
        ? doseCount.toInt().toString()
        : doseCount.toString();
    return '$countStr $dosageForm • $mealRule';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'isoDrugId': isoDrugId,
        'name': name,
        'activeIngredient': activeIngredient,
        'drugClass': drugClass,
        'golongan': golongan,
        'strength': strength,
        'unit': unit,
        'doseCount': doseCount,
        'dosageForm': dosageForm,
        'maxDailyDose': maxDailyDose,
        'minIntervalHours': minIntervalHours,
        'mealRule': mealRule,
        'mustFinish': mustFinish,
        'times': times,
        'isActive': isActive,
      };

  factory MedicationSchedule.fromJson(Map<String, dynamic> json) {
    return MedicationSchedule(
      id: json['id'] as String,
      isoDrugId: json['isoDrugId'] as String?,
      name: json['name'] as String,
      activeIngredient: json['activeIngredient'] as String? ?? json['name'] as String,
      drugClass: json['drugClass'] as String? ?? 'Umum',
      golongan: json['golongan'] as String? ?? 'obat_bebas',
      strength: (json['strength'] as num?)?.toDouble() ?? 500,
      unit: json['unit'] as String? ?? 'mg',
      doseCount: (json['doseCount'] as num?)?.toDouble() ?? 1,
      dosageForm: json['dosageForm'] as String? ?? 'Tablet',
      maxDailyDose: (json['maxDailyDose'] as num?)?.toDouble() ?? 4000,
      minIntervalHours: (json['minIntervalHours'] as num?)?.toInt() ?? 4,
      mealRule: json['mealRule'] as String? ?? 'Sesudah makan',
      mustFinish: json['mustFinish'] as bool? ?? false,
      times: List<String>.from(json['times'] as List? ?? ['08:00']),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class MedicationLog {
  final String id;
  final String medicationId;
  final String medicationName;
  final String dateKey;
  final String scheduledTime;
  final bool taken;
  final String? takenAt;

  const MedicationLog({
    required this.id,
    required this.medicationId,
    required this.medicationName,
    required this.dateKey,
    required this.scheduledTime,
    required this.taken,
    this.takenAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicationId': medicationId,
        'medicationName': medicationName,
        'dateKey': dateKey,
        'scheduledTime': scheduledTime,
        'taken': taken,
        'takenAt': takenAt,
      };

  factory MedicationLog.fromJson(Map<String, dynamic> json) {
    return MedicationLog(
      id: json['id'] as String,
      medicationId: json['medicationId'] as String,
      medicationName: json['medicationName'] as String,
      dateKey: json['dateKey'] as String,
      scheduledTime: json['scheduledTime'] as String,
      taken: json['taken'] as bool? ?? false,
      takenAt: json['takenAt'] as String?,
    );
  }
}

class UserProfile {
  final String name;
  final String email;
  final bool notificationsEnabled;
  final bool soundEnabled;

  const UserProfile({
    required this.name,
    required this.email,
    this.notificationsEnabled = true,
    this.soundEnabled = true,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    bool? notificationsEnabled,
    bool? soundEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'notificationsEnabled': notificationsEnabled,
        'soundEnabled': soundEnabled,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? 'Pengguna Medicare',
      email: json['email'] as String? ?? 'pengguna@medicare.id',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
    );
  }
}
