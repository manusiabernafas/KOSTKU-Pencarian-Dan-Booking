import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import 'auth_controller.dart';

/// Controller form LoginView.
///
/// Akun test ReqRes API:
/// - Email: `eve.holt@reqres.in`
/// - Password: `cityslicka`
class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final selectedRole = KostkuRole.user.obs;

  AuthController get authController => Get.find<AuthController>();

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void selectRole(KostkuRole role) {
    selectedRole.value = role;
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
    return null;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    authController.clearError();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await authController.login(
      email: emailController.text,
      password: passwordController.text,
      role: selectedRole.value,
    );

    if (success) {
      await showKostkuStatusDialog(
        icon: Icons.check_circle_outline_rounded,
        iconColor: const Color(0xFF237A4B),
        iconBackground: const Color(0xFFE5F3EA),
        title: 'Login Berhasil',
        message:
            'Selamat datang kembali di KostKu.\nMengarahkan ke beranda sesuai role akunmu.',
        buttonLabel: 'Lanjutkan ke Beranda',
        autoDismissDuration: const Duration(seconds: 2),
        onConfirm: () {
          Get.offAllNamed(AppRoutes.home);
          showKostkuSuccessSnackbar(
            title: 'Login Berhasil',
            message: 'Selamat datang kembali di Kostku!',
          );
        },
      );
    } else {
      final errMsg = authController.errorMessage.value ??
          'Email atau kata sandi tidak sesuai.\nSilakan periksa kembali data masukmu.';
      await showKostkuStatusDialog(
        icon: Icons.error_outline_rounded,
        iconColor: KostkuColors.errorText,
        iconBackground: KostkuColors.errorBackground,
        title: 'Login Gagal',
        message: errMsg,
        buttonLabel: 'Coba Lagi',
        isSecondaryButton: true,
        onConfirm: () {},
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
