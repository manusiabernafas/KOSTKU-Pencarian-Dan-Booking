import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';

/// Model slide carousel pada halaman Welcome KostKu.
class WelcomeSlide {
  final String badge;
  final String title;
  final String subtitle;
  final String assetPath;
  final IconData badgeIcon;

  const WelcomeSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.badgeIcon,
  });
}

/// Controller halaman Selamat Datang di KostKu sebelum Login/Register.
class WelcomeController extends GetxController {
  final pageController = PageController();
  final currentSlide = 0.obs;

  final List<WelcomeSlide> slides = const [
    WelcomeSlide(
      badge: 'Bangunan Modern',
      title: 'Temukan Kost Impianmu',
      subtitle: 'Hunian asri, strategis, dan dekat kampus maupun kantor',
      assetPath: 'assets/images/kost_modern.jpg',
      badgeIcon: Icons.apartment_rounded,
    ),
    WelcomeSlide(
      badge: 'Kamar Nyaman',
      title: 'Fasilitas Lengkap & Bersih',
      subtitle: 'Siap huni dengan Wi-Fi cepat, AC, dan lingkungan tenang',
      assetPath: 'assets/images/kost_room.jpg',
      badgeIcon: Icons.bed_rounded,
    ),
    WelcomeSlide(
      badge: 'Booking Mudah',
      title: 'Pesan Cepat Tanpa Ribet',
      subtitle: 'Cek ketersediaan kamar dan ajukan sewa langsung dari aplikasi',
      assetPath: 'assets/images/kost_lounge.jpg',
      badgeIcon: Icons.verified_user_rounded,
    ),
  ];

  void onPageChanged(int index) {
    currentSlide.value = index;
  }

  void previousSlide() {
    final prev = (currentSlide.value - 1 + slides.length) % slides.length;
    pageController.animateToPage(
      prev,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void nextSlide() {
    final next = (currentSlide.value + 1) % slides.length;
    pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void goToLogin() {
    Get.toNamed(AppRoutes.login);
  }

  void goToRegister() {
    Get.toNamed(AppRoutes.roleSelection);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
