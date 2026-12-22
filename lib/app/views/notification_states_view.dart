import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';

/// Layar pratinjau State Dialog Aplikasi — Popup & Notifikasi (4 Status).
class NotificationStatesView extends StatelessWidget {
  const NotificationStatesView({super.key});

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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'State Dialog Aplikasi',
                              style: TextStyle(
                                color: KostkuColors.secondaryText,
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              'Popup & Notifikasi',
                              style: TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: KostkuColors.softCreamInput,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: KostkuColors.cardBorder),
                        ),
                        child: const Text(
                          '4 Status',
                          style: TextStyle(
                            color: KostkuColors.espressoBrown,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  KostkuStatusCard(
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: const Color(0xFF237A4B),
                    iconBackground: const Color(0xFFE5F3EA),
                    title: 'Login Berhasil',
                    message:
                        'Selamat datang kembali di KostKu.\nMengarahkan ke beranda sesuai role akunmu.',
                    buttonLabel: 'Lanjutkan ke Beranda',
                    onPressed: () {
                      showKostkuSuccessSnackbar(
                        title: 'Login Berhasil',
                        message: 'Selamat datang kembali di KostKu!',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  KostkuStatusCard(
                    icon: Icons.error_outline_rounded,
                    iconColor: KostkuColors.errorText,
                    iconBackground: KostkuColors.errorBackground,
                    title: 'Login Gagal',
                    message:
                        'Email atau kata sandi tidak sesuai.\nSilakan periksa kembali data masukmu.',
                    buttonLabel: 'Coba Lagi',
                    isSecondaryButton: true,
                    onPressed: () {
                      showKostkuStatusDialog(
                        icon: Icons.error_outline_rounded,
                        iconColor: KostkuColors.errorText,
                        iconBackground: KostkuColors.errorBackground,
                        title: 'Login Gagal',
                        message:
                            'Email atau kata sandi tidak sesuai.\nSilakan periksa kembali data masukmu.',
                        buttonLabel: 'Coba Lagi',
                        isSecondaryButton: true,
                        onConfirm: () {},
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  KostkuStatusCard(
                    icon: Icons.person_add_alt_1_outlined,
                    iconColor: const Color(0xFF237A4B),
                    iconBackground: const Color(0xFFE5F3EA),
                    title: 'Registrasi Berhasil',
                    message:
                        'Akun KostKu berhasil dibuat. Kamu siap mencari atau mengelola kost impian.',
                    buttonLabel: 'Mulai Sekarang',
                    onPressed: () {
                      showKostkuSuccessSnackbar(
                        title: 'Registrasi Berhasil',
                        message: 'Akun KostKu berhasil dibuat.',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  KostkuStatusCard(
                    icon: Icons.event_available_rounded,
                    iconColor: KostkuColors.caramelAccent,
                    iconBackground: const Color(0xFFF7EBDD),
                    title: 'Booking Berhasil Diajukan',
                    message:
                        'Pesanan disimpan ke SQLite lokal dengan status Menunggu Konfirmasi Admin.',
                    buttonLabel: 'Lihat Riwayat Booking',
                    onPressed: () {
                      showKostkuSuccessSnackbar(
                        title: 'Booking Diajukan',
                        message:
                            'Status pesanan: Menunggu Konfirmasi Admin.',
                      );
                    },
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
