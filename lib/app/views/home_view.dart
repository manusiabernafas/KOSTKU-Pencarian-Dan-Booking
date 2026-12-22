import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_logo.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kostku Home'),
        actions: [
          IconButton(
            tooltip: 'Popup & Notifikasi',
            onPressed: () => Get.toNamed(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: authController.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KostkuLogo(size: 88),
              const SizedBox(height: 16),
              const Text(
                'Selamat Datang',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Obx(() {
                final displayUser = authController.userName.value ??
                    authController.userEmail.value ??
                    'Penghuni Kostku';
                final role = authController.userRole.value;
                final property = authController.propertyName.value;
                return Column(
                  children: [
                    Text(
                      displayUser,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: role.badgeBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            role.badgeIcon,
                            size: 14,
                            color: role.badgeForeground,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            property != null && property.isNotEmpty
                                ? '${role.label} • $property'
                                : role.label,
                            style: TextStyle(
                              color: role.badgeForeground,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.list),
                child: const Text('Lihat Daftar Item'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.notifications),
                child: const Text('Popup & Notifikasi'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.settings),
                child: const Text('Pengaturan'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: authController.logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: KostkuColors.caramelAccent,
                  side: const BorderSide(color: KostkuColors.caramelAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
