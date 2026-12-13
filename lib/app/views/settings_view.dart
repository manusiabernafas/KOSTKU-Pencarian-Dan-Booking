import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';
import '../theme/kostku_theme.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SettingsController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          Obx(
            () => SwitchListTile(
              title: const Text('Mode Gelap'),
              subtitle: const Text(
                'Tersimpan otomatis, tetap aktif saat aplikasi dibuka lagi',
              ),
              value: c.isDark.value,
              onChanged: c.toggleTheme,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.logout_rounded,
              color: KostkuColors.caramelAccent,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: KostkuColors.caramelAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Obx(
              () => Text(
                authController.userEmail.value ?? 'Keluar dari sesi saat ini',
              ),
            ),
            onTap: authController.logout,
          ),
        ],
      ),
    );
  }
}
