import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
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

  AuthController get authController => Get.find<AuthController>();

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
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
    );

    if (success) {
      Get.offAllNamed(AppRoutes.home);
      showKostkuSuccessSnackbar(
        title: 'Login Berhasil',
        message: 'Selamat datang kembali di Kostku!',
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
