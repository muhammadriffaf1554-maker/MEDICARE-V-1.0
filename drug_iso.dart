class DrugIso {
  final String id;
  final String genericName;
  final String activeIngredient;
  final String drugClass;
  final List<String> brands;
  final String category;
  final String golongan;
  final double strength;
  final String unit;
  final String dosageForm;
  final double usualDoseCount;
  final int usualFreq;
  final double maxDailyDose;
  final int minIntervalHours;
  final String mealRule;
  final bool mustFinish;
  final String indication;
  final String warnings;
  final String sideEffects;
  final String contraindications;

  const DrugIso({
    required this.id,
    required this.genericName,
    required this.activeIngredient,
    required this.drugClass,
    required this.brands,
    required this.category,
    required this.golongan,
    required this.strength,
    required this.unit,
    required this.dosageForm,
    required this.usualDoseCount,
    required this.usualFreq,
    required this.maxDailyDose,
    required this.minIntervalHours,
    required this.mealRule,
    required this.mustFinish,
    required this.indication,
    required this.warnings,
    required this.sideEffects,
    required this.contraindications,
  });

  String get golonganLabel {
    switch (golongan) {
      case 'obat_bebas':
        return 'Obat Bebas';
      case 'obat_bebas_terbatas':
        return 'Obat Bebas Terbatas';
      case 'obat_keras':
      default:
        return 'Obat Keras (Resep Dokter)';
    }
  }
}

class DrugInteractionRule {
  final String targetA;
  final String targetB;
  final String severity;
  final String message;

  const DrugInteractionRule({
    required this.targetA,
    required this.targetB,
    required this.severity,
    required this.message,
  });
}
