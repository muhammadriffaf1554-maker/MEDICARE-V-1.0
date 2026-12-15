import 'package:flutter/material.dart';
import '../models/medication_schedule.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  final UserProfile user;
  final ValueChanged<UserProfile> onUpdateUser;
  final VoidCallback onResetDemo;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.onUpdateUser,
    required this.onResetDemo,
    required this.onLogout,
  });

  void _editProfileDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Data Diri'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 42)),
            onPressed: () {
              onUpdateUser(user.copyWith(
                name: nameCtrl.text.trim().isEmpty ? user.name : nameCtrl.text.trim(),
                email: emailCtrl.text.trim().isEmpty ? user.email : emailCtrl.text.trim(),
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'M',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editProfileDialog(context),
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Alarm & Notifikasi Android', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Jadwalkan pengingat otomatis tepat waktu'),
                  value: user.notificationsEnabled,
                  onChanged: (v) => onUpdateUser(user.copyWith(notificationsEnabled: v)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                  title: const Text('Uji Bunyi Notifikasi Sekarang', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Kirim notifikasi percobaan ke sistem Android'),
                  onTap: () async {
                    await NotificationService.instance.showTestAlarm();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notifikasi uji coba dikirim!')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded, color: AppColors.warning),
                  title: const Text('Reset Data Demo', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Kembalikan jadwal contoh Paracetamol & Vitamin D3'),
                  onTap: onResetDemo,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary),
                  title: const Text('Tentang MEDICARE v2.0', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Referensi: ISO Indonesia & Standar Penandaan BPOM RI'),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'MEDICARE',
                      applicationVersion: 'v2.0.0 Android',
                      children: const [
                        Text(
                          'Aplikasi pengingat minum obat & pemantau batas dosis harian berbasis referensi ISO Indonesia. Informasi dalam aplikasi ini bersifat edukatif dan tidak menggantikan konsultasi dokter atau apoteker.',
                        ),
                      ],
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                  title: const Text(
                    'Keluar Akun',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.danger),
                  ),
                  onTap: onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
