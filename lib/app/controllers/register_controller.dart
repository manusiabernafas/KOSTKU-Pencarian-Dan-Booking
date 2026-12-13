import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../widgets/kostku_auth_widgets.dart';
import 'auth_controller.dart';

/// Controller form RegisterView.
///
/// Akun test ReqRes API:
/// - Email: `eve.holt@reqres.in`
/// - Password: `cityslicka`
class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final agreedToTerms = false.obs;
  final termsError = RxnString();

  AuthController get authController => Get.find<AuthController>();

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
      return 'Nama lengkap wajib diisi';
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
      termsError.value =
          'Anda harus menyetujui Syarat & Ketentuan serta Kebijakan Privasi Kostku.';
    }

    if (!isFormValid || !agreedToTerms.value) {
      return;
    }

    final success = await authController.register(
      name: nameController.text,
      phone: phoneController.text,
      email: emailController.text,
      password: passwordController.text,
    );

    if (success) {
      Get.offAllNamed(AppRoutes.home);
      showKostkuSuccessSnackbar(
        title: 'Pendaftaran Berhasil',
        message: 'Akun Kostku Anda berhasil dibuat.',
      );
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
