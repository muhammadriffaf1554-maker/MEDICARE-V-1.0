import 'package:flutter/material.dart';
import '../models/medication_schedule.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  final ValueChanged<UserProfile> onAuthenticated;

  const WelcomeScreen({super.key, required this.onAuthenticated});

  void _openAuthSheet(BuildContext context, {required bool isRegister}) {
    final nameCtrl = TextEditingController(text: isRegister ? '' : 'Siti Nurhaliza');
    final emailCtrl = TextEditingController(text: isRegister ? '' : 'siti@email.com');
    final passCtrl = TextEditingController(text: isRegister ? '' : '12345678');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isRegister ? 'Daftar Akun MEDICARE' : 'Masuk ke MEDICARE',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isRegister
                    ? 'Buat profil lokal untuk memantau jadwal & keamanan dosis obat.'
                    : 'Gunakan akun demo atau email Anda untuk langsung masuk.',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              if (isRegister) ...[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata Sandi',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  final email = emailCtrl.text.trim().isEmpty
                      ? 'siti@email.com'
                      : emailCtrl.text.trim();
                  final name = nameCtrl.text.trim().isEmpty
                      ? (email.contains('@') ? email.split('@').first : 'Pengguna Medicare')
                      : nameCtrl.text.trim();
                  Navigator.pop(ctx);
                  onAuthenticated(UserProfile(name: name, email: email));
                },
                child: Text(isRegister ? 'Daftar & Mulai' : 'Masuk Sekarang'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(65),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.medication_liquid_rounded,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'MEDICARE',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your Medication Reminder & ISO Safety Companion',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Minum obat tepat waktu, pantau batas dosis harian berdasarkan ISO Indonesia, dan cegah interaksi obat berbahaya.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    _FeatureRow(
                      icon: Icons.verified_user_rounded,
                      text: '32 Monografi Obat ISO Indonesia & Simbol BPOM',
                    ),
                    SizedBox(height: 10),
                    _FeatureRow(
                      icon: Icons.shield_outlined,
                      text: 'Validasi Overdosis, Duplikasi Zat Aktif & Interaksi',
                    ),
                    SizedBox(height: 10),
                    _FeatureRow(
                      icon: Icons.notifications_active_outlined,
                      text: 'Alarm Pengingat Android Tepat Waktu (Offline)',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => _openAuthSheet(context, isRegister: false),
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _openAuthSheet(context, isRegister: true),
                child: const Text('Daftar Akun Baru'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
