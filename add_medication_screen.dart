import 'package:flutter/material.dart';
import '../data/iso_drug_database.dart';
import '../models/drug_iso.dart';
import '../models/medication_schedule.dart';
import '../services/dose_validator.dart';
import '../theme/app_theme.dart';
import '../widgets/bpom_badge.dart';

class AddMedicationScreen extends StatefulWidget {
  final List<MedicationSchedule> existingSchedules;
  final DrugIso? preselectedDrug;

  const AddMedicationScreen({
    super.key,
    required this.existingSchedules,
    this.preselectedDrug,
  });

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  DrugIso? _selectedIso;
  final _nameCtrl = TextEditingController();
  final _ingredientCtrl = TextEditingController();
  final _strengthCtrl = TextEditingController(text: '500');
  final _doseCountCtrl = TextEditingController(text: '1');
  final _maxDailyCtrl = TextEditingController(text: '4000');

  String _unit = 'mg';
  String _dosageForm = 'Tablet';
  String _golongan = 'obat_bebas';
  String _drugClass = 'Umum';
  String _mealRule = 'Sesudah makan';
  int _minIntervalHours = 4;
  bool _mustFinish = false;
  int _frequency = 2;
  List<String> _times = ['08:00', '20:00'];

  static const _mealOptions = [
    'Sesudah makan',
    'Sebelum makan',
    'Bersama makan',
    'Sesudah atau sebelum makan',
    'Malam hari sebelum tidur',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.preselectedDrug != null) {
      _applyIsoDrug(widget.preselectedDrug!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ingredientCtrl.dispose();
    _strengthCtrl.dispose();
    _doseCountCtrl.dispose();
    _maxDailyCtrl.dispose();
    super.dispose();
  }

  List<String> _defaultTimesForFreq(int freq) {
    switch (freq) {
      case 1:
        return ['08:00'];
      case 2:
        return ['08:00', '20:00'];
      case 3:
        return ['07:00', '14:00', '21:00'];
      case 4:
        return ['06:00', '12:00', '18:00', '23:00'];
      default:
        return List.generate(freq, (i) {
          final h = (6 + (i * (18 ~/ freq))).clamp(0, 23);
          return '${h.toString().padLeft(2, '0')}:00';
        });
    }
  }

  void _applyIsoDrug(DrugIso drug) {
    setState(() {
      _selectedIso = drug;
      _nameCtrl.text = drug.genericName;
      _ingredientCtrl.text = drug.activeIngredient;
      _strengthCtrl.text = drug.strength.toInt().toString();
      _doseCountCtrl.text = drug.usualDoseCount == drug.usualDoseCount.roundToDouble()
          ? drug.usualDoseCount.toInt().toString()
          : drug.usualDoseCount.toString();
      _maxDailyCtrl.text = drug.maxDailyDose.toInt().toString();
      _unit = drug.unit;
      _dosageForm = drug.dosageForm;
      _golongan = drug.golongan;
      _drugClass = drug.drugClass;
      _minIntervalHours = drug.minIntervalHours;
      _mustFinish = drug.mustFinish;
      _mealRule = _mealOptions.contains(drug.mealRule) ? drug.mealRule : drug.mealRule;
      _frequency = drug.usualFreq.clamp(1, 4);
      _times = _defaultTimesForFreq(_frequency);
    });
  }

  Future<void> _pickIsoDrugModal() async {
    final searchCtrl = TextEditingController();
    final picked = await showModalBottomSheet<DrugIso>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final results = IsoDrugDatabase.search(searchCtrl.text);
            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.78,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    child: TextField(
                      controller: searchCtrl,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama generik, merek (Sanmol, Ponstan)...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final d = results[idx];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          leading: BpomBadge(golongan: d.golongan, size: 22),
                          title: Text(
                            d.genericName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          subtitle: Text(
                            'Merek: ${d.brands.take(3).join(', ')} • Maks ${d.maxDailyDose.toInt()} ${d.unit}/hari',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pop(ctx, d),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (picked != null) {
      _applyIsoDrug(picked);
    }
  }

  Future<void> _pickTime(int index) async {
    final parts = _times[index].split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final res = await showTimePicker(context: context, initialTime: initial);
    if (res != null) {
      setState(() {
        _times[index] =
            '${res.hour.toString().padLeft(2, '0')}:${res.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  DoseValidationResult _currentValidation() {
    final strength = double.tryParse(_strengthCtrl.text.trim()) ?? 500;
    final doseCount = double.tryParse(_doseCountCtrl.text.trim()) ?? 1;
    final maxDaily = double.tryParse(_maxDailyCtrl.text.trim()) ?? 4000;
    final ingredient = _ingredientCtrl.text.trim().isEmpty
        ? _nameCtrl.text.trim()
        : _ingredientCtrl.text.trim();

    return DoseValidator.validate(
      activeIngredient: ingredient,
      drugClass: _drugClass,
      strength: strength,
      unit: _unit,
      doseCount: doseCount,
      times: _times,
      maxDailyDose: maxDaily,
      minIntervalHours: _minIntervalHours,
      existingSchedules: widget.existingSchedules,
    );
  }

  void _saveMedication() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama obat atau pilih dari Katalog ISO.')),
      );
      return;
    }

    final validation = _currentValidation();
    if (validation.level == SafetyLevel.danger) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Expanded(child: Text('Peringatan Overdosis ISO')),
            ],
          ),
          content: Text(
            'Total dosis harian (${validation.combinedDailyDose.toInt()} ${validation.unit}) melebihi batas aman ISO (${validation.maxDailyDose.toInt()} ${validation.unit}/hari). Sesuaikan ke dosis aman atau pastikan sesuai resep dokter.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (validation.suggestedSafeFreq != null) {
                  setState(() {
                    _frequency = validation.suggestedSafeFreq!.clamp(1, 4);
                    _times = _defaultTimesForFreq(_frequency);
                  });
                }
              },
              child: const Text('Sesuaikan Dosis Aman'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(120, 44),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _commitAndPop();
              },
              child: const Text('Tetap Simpan'),
            ),
          ],
        ),
      );
      return;
    }

    _commitAndPop();
  }

  void _commitAndPop() {
    final strength = double.tryParse(_strengthCtrl.text.trim()) ?? 500;
    final doseCount = double.tryParse(_doseCountCtrl.text.trim()) ?? 1;
    final maxDaily = double.tryParse(_maxDailyCtrl.text.trim()) ?? 4000;
    final ingredient = _ingredientCtrl.text.trim().isEmpty
        ? _nameCtrl.text.trim()
        : _ingredientCtrl.text.trim();

    final sortedTimes = List<String>.from(_times)..sort();

    final schedule = MedicationSchedule(
      id: 'med_${DateTime.now().millisecondsSinceEpoch}',
      isoDrugId: _selectedIso?.id,
      name: _nameCtrl.text.trim(),
      activeIngredient: ingredient,
      drugClass: _drugClass,
      golongan: _golongan,
      strength: strength,
      unit: _unit,
      doseCount: doseCount,
      dosageForm: _dosageForm,
      maxDailyDose: maxDaily,
      minIntervalHours: _minIntervalHours,
      mealRule: _mealRule,
      mustFinish: _mustFinish,
      times: sortedTimes,
    );
    Navigator.pop(context, schedule);
  }

  @override
  Widget build(BuildContext context) {
    final val = _currentValidation();
    final Color statusColor = val.level == SafetyLevel.danger
        ? AppColors.danger
        : (val.level == SafetyLevel.warning ? AppColors.warning : AppColors.safe);
    final Color statusBg = val.level == SafetyLevel.danger
        ? AppColors.dangerBg
        : (val.level == SafetyLevel.warning ? AppColors.warningBg : AppColors.safeBg);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Jadwal Obat'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Quick ISO Picker Banner
          InkWell(
            onTap: _pickIsoDrugModal,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primary.withAlpha(80)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedIso == null
                              ? 'Pilih dari Database ISO (32 Obat)'
                              : 'ISO Terpilih: ${_selectedIso!.genericName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _selectedIso == null
                              ? 'Otomatis isi batas dosis harian, interval & interaksi'
                              : 'Batas ISO: ${_selectedIso!.maxDailyDose.toInt()} ${_selectedIso!.unit}/hari • ${_selectedIso!.golonganLabel}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.search_rounded, color: AppColors.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nama Obat',
              hintText: 'Contoh: Paracetamol 500 mg',
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _strengthCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Kekuatan ($_unit)',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _doseCountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Jml ($_dosageForm)',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _maxDailyCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Batas ISO/hr',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Frequency Selector
          const Text(
            'Frekuensi Minum per Hari',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [1, 2, 3, 4].map((f) {
              final selected = _frequency == f;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: f < 4 ? 8 : 0),
                  child: ChoiceChip(
                    label: Center(child: Text('${f}x/hari')),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _frequency = f;
                        _times = _defaultTimesForFreq(f);
                      });
                    },
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Time Pickers
          const Text(
            'Waktu Konsumsi (Ketuk untuk ubah jam)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_times.length, (idx) {
              return ActionChip(
                avatar: const Icon(Icons.access_time_rounded, size: 18, color: AppColors.primary),
                label: Text(
                  _times[idx],
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.border),
                onPressed: () => _pickTime(idx),
              );
            }),
          ),
          const SizedBox(height: 14),

          // Meal Rule
          DropdownButtonFormField<String>(
            value: _mealOptions.contains(_mealRule) ? _mealRule : null,
            decoration: InputDecoration(
              labelText: 'Aturan Minum',
              hintText: _mealRule,
            ),
            items: _mealOptions
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _mealRule = v);
            },
          ),
          const SizedBox(height: 18),

          // Real-Time ISO Safety Meter Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: statusColor.withAlpha(110), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      val.level == SafetyLevel.danger
                          ? Icons.dangerous_rounded
                          : (val.level == SafetyLevel.warning
                              ? Icons.warning_amber_rounded
                              : Icons.verified_rounded),
                      color: statusColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        val.level == SafetyLevel.danger
                            ? 'MELEBIHI BATAS HARIAN ISO!'
                            : (val.level == SafetyLevel.warning
                                ? 'Perhatian Klinis / Mendekati Batas'
                                : 'Dosis Harian Aman (Standar ISO)'),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: statusColor,
                        ),
                      ),
                    ),
                    Text(
                      '${val.percentage.round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (val.percentage / 100.0).clamp(0.0, 1.0),
                    minHeight: 9,
                    backgroundColor: Colors.white,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Akumulasi zat aktif: ${val.combinedDailyDose.toInt()} ${val.unit} / Maks. ${val.maxDailyDose.toInt()} ${val.unit} per hari'
                  '${val.existingDailyDose > 0 ? ' (termasuk ${val.existingDailyDose.toInt()} ${val.unit} dari jadwal aktif lain)' : ''}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                ),
                if (val.hasDuplication) ...[
                  const SizedBox(height: 8),
                  Text(
                    '• Duplikasi zat aktif terdeteksi dengan: ${val.duplicatedNames.join(', ')}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.danger),
                  ),
                ],
                for (final w in val.intervalWarnings) ...[
                  const SizedBox(height: 6),
                  Text('• $w', style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                ],
                for (final w in val.interactionWarnings) ...[
                  const SizedBox(height: 6),
                  Text(
                    '• $w',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.danger),
                  ),
                ],
                if (val.level == SafetyLevel.danger && val.suggestedSafeFreq != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        minimumSize: const Size(double.infinity, 38),
                      ),
                      onPressed: () {
                        setState(() {
                          _frequency = val.suggestedSafeFreq!.clamp(1, 4);
                          _times = _defaultTimesForFreq(_frequency);
                        });
                      },
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: Text('Sesuaikan ke Dosis Aman (${val.suggestedSafeFreq}x/hari)'),
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (_mustFinish) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Antibiotik: Wajib dihabiskan sesuai durasi resep dokter meski gejala sudah membaik.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _saveMedication,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Simpan & Aktifkan Alarm'),
          ),
        ],
      ),
    );
  }
}
