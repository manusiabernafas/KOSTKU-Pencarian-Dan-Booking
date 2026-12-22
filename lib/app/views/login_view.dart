import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  void _navigateBack() {
    controller.authController.clearError();
    if (Get.previousRoute == AppRoutes.welcome) {
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.welcome);
    }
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
                          onTap: _navigateBack,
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
                        child: Text(
                          'Masuk Akun',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: KostkuColors.espressoBrown,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const KostkuLogo(size: 80),
                  const SizedBox(height: 16),
                  const Text(
                    'Selamat Datang Kembali',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Masuk ke akun Kostku untuk kelola pesanan dan\nkost favoritmu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  KostkuAuthCard(
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() {
                            final err =
                                controller.authController.errorMessage.value;
                            if (err == null || err.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: KostkuErrorBanner(message: err),
                            );
                          }),
                          KostkuInputField(
                            label: 'Email',
                            hintText: 'eve.holt@reqres.in',
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: controller.validateEmail,
                          ),
                          const SizedBox(height: 16),
                          Obx(
                            () => KostkuInputField(
                              label: 'Kata Sandi',
                              hintText: 'Masukkan kata sandi',
                              controller: controller.passwordController,
                              textInputAction: TextInputAction.done,
                              obscureText: controller.obscurePassword.value,
                              validator: controller.validatePassword,
                              onFieldSubmitted: (_) => controller.submit(),
                              suffixIcon: IconButton(
                                onPressed: controller.togglePasswordVisibility,
                                icon: Icon(
                                  controller.obscurePassword.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: KostkuColors.secondaryText,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Obx(
                            () => KostkuPrimaryButton(
                              label: 'Masuk Sekarang',
                              isLoading:
                                  controller.authController.isLoading.value,
                              onPressed: controller.submit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun KostKu? ',
                        style: TextStyle(
                          color: KostkuColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          controller.authController.clearError();
                          Get.toNamed(AppRoutes.register);
                        },
                        child: const Text(
                          'Daftar Sekarang',
                          style: TextStyle(
                            color: KostkuColors.caramelAccent,
                            fontSize: 14,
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
