import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../widgets/kostku_auth_widgets.dart';
import 'auth_controller.dart';

/// Controller form RegisterView sesuai peran (Pencari Kost / Pemilik Kost).
///
/// Akun test ReqRes API:
/// - Email: `eve.holt@reqres.in`
/// - Password: `cityslicka`
class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final propertyNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final role = KostkuRole.user.obs;
  final obscurePassword = true.obs;
  final agreedToTerms = false.obs;
  final termsError = RxnString();

  AuthController get authController => Get.find<AuthController>();

  bool get isAdmin => role.value == KostkuRole.admin;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['role'] is KostkuRole) {
      role.value = args['role'] as KostkuRole;
    }
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleTerms(bool? value) {
    agreedToTerms.value = value ?? false;
    if (agreedToTerms.value) {
      termsError.value = null;
    }
  }

  String? validateName(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return isAdmin
          ? 'Nama pemilik / pengelola wajib diisi'
          : 'Nama lengkap wajib diisi';
    }
    return null;
  }

  String? validatePropertyName(String? value) {
    if (!isAdmin) return null;
    if ((value?.trim() ?? '').isEmpty) {
      return 'Nama properti kost wajib diisi';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nomor ponsel WhatsApp wajib diisi';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 9) {
      return 'Nomor ponsel tidak valid';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!GetUtils.isEmail(trimmed)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 8) {
      return 'Kata sandi minimal 8 karakter';
    }
    return null;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    authController.clearError();
    termsError.value = null;

    final isFormValid = formKey.currentState?.validate() ?? false;
    if (!agreedToTerms.value) {
      termsError.value = isAdmin
          ? 'Anda harus menyetujui Syarat & Ketentuan Mitra Pemilik KostKu.'
          : 'Anda harus menyetujui Syarat & Ketentuan serta Kebijakan Privasi Kostku.';
    }

    if (!isFormValid || !agreedToTerms.value) {
      return;
    }

    final success = await authController.register(
      name: nameController.text,
      phone: phoneController.text,
      email: emailController.text,
      password: passwordController.text,
      role: role.value,
      property: isAdmin ? propertyNameController.text : null,
    );

    if (success) {
      await showKostkuStatusDialog(
        icon: Icons.person_add_alt_1_outlined,
        iconColor: const Color(0xFF237A4B),
        iconBackground: const Color(0xFFE5F3EA),
        title: 'Registrasi Berhasil',
        message:
            'Akun KostKu berhasil dibuat. Kamu siap mencari atau mengelola kost impian.',
        buttonLabel: 'Mulai Sekarang',
        autoDismissDuration: const Duration(seconds: 2),
        onConfirm: () {
          Get.offAllNamed(AppRoutes.home);
          showKostkuSuccessSnackbar(
            title: 'Pendaftaran Berhasil',
            message: 'Akun KostKu Anda berhasil dibuat.',
          );
        },
      );
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    propertyNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
