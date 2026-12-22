import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/kostku_auth_widgets.dart';

/// Controller pemulihan akun (Lupa Kata Sandi).
class ForgotPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final contactController = TextEditingController();
  final isSubmitting = false.obs;

  String? validateContact(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email atau nomor WhatsApp wajib diisi';
    }
    final isEmail = GetUtils.isEmail(trimmed);
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (!isEmail && digitsOnly.length < 9) {
      return 'Masukkan email atau nomor WhatsApp yang valid';
    }
    return null;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isSubmitting.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    isSubmitting.value = false;

    final target = contactController.text.trim();
    await showKostkuStatusDialog(
      icon: Icons.mark_email_read_outlined,
      iconColor: const Color(0xFF237A4B),
      iconBackground: const Color(0xFFE5F3EA),
      title: 'Kode OTP Terkirim',
      message:
          'Kami telah mengirimkan kode OTP pemulihan akun ke $target. Silakan periksa kotak masuk atau pesan WhatsApp Anda.',
      buttonLabel: 'Kembali ke Masuk Akun',
      onConfirm: () => Get.back<void>(),
    );
  }

  @override
  void onClose() {
    contactController.dispose();
    super.onClose();
  }
}
