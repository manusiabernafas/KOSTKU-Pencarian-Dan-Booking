import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const KostkuLogo(size: 88),
                  const SizedBox(height: 18),
                  const Text(
                    'Masuk ke Kostku',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tempat Tinggal, Rasa Seperti Rumah',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 28),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun? ',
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
                          'Daftar',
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
