import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/role_selection_controller.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class RoleSelectionView extends GetView<RoleSelectionController> {
  const RoleSelectionView({super.key});

  void _goToLogin() {
    Get.offNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Material(
                        color: KostkuColors.ivoryCard,
                        shape: const CircleBorder(
                          side: BorderSide(color: KostkuColors.cardBorder),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Get.back<void>(),
                          child: const SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: KostkuColors.espressoBrown,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            KostkuLogo(size: 32),
                            SizedBox(width: 8),
                            Text(
                              'KostKu',
                              style: TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Langkah 1 dari 2',
                    style: TextStyle(
                      color: KostkuColors.caramelAccent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pilih Peran Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pilih peran yang paling sesuai agar kami dapat menyiapkan halaman pendaftaran yang tepat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Obx(
                    () => Column(
                      children: [
                        _RoleOptionCard(
                          role: KostkuRole.user,
                          badgeText: 'Untuk Mahasiswa & Pekerja',
                          description:
                              'Cari kost berdasarkan lokasi dan harga, simpan favorit, serta ajukan booking kamar dengan mudah.',
                          selected:
                              controller.selectedRole.value == KostkuRole.user,
                          onTap: () => controller.selectRole(KostkuRole.user),
                        ),
                        const SizedBox(height: 16),
                        _RoleOptionCard(
                          role: KostkuRole.admin,
                          badgeText: 'Untuk Pengelola Properti',
                          description:
                              'Kelola informasi kost, unggah foto kamar, pantau ketersediaan, dan konfirmasi permintaan booking.',
                          selected:
                              controller.selectedRole.value == KostkuRole.admin,
                          onTap: () => controller.selectRole(KostkuRole.admin),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Obx(() {
                    final isUser =
                        controller.selectedRole.value == KostkuRole.user;
                    final label = isUser
                        ? 'Lanjut Daftar Pencari Kost →'
                        : 'Lanjut Daftar Pemilik Kost →';
                    return KostkuPrimaryButton(
                      label: label,
                      onPressed: controller.continueToRegister,
                    );
                  }),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(
                          color: KostkuColors.secondaryText,
                          fontSize: 13.5,
                        ),
                      ),
                      GestureDetector(
                        onTap: _goToLogin,
                        child: const Text(
                          'Masuk sekarang.',
                          style: TextStyle(
                            color: KostkuColors.caramelAccent,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final KostkuRole role;
  final String badgeText;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.role,
    required this.badgeText,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KostkuColors.ivoryCard : const Color(0xFFFAF1E7),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? KostkuColors.espressoBrown
                  : KostkuColors.cardBorder,
              width: selected ? 1.8 : 1.1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: role.badgeBackground,
                ),
                child: Icon(
                  role.badgeIcon,
                  color: role.badgeForeground,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                badgeText,
                                style: TextStyle(
                                  color: role.badgeForeground,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                role.label,
                                style: const TextStyle(
                                  color: KostkuColors.espressoBrown,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected
                              ? KostkuColors.espressoBrown
                              : KostkuColors.dotInactive,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        color: KostkuColors.secondaryText,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
