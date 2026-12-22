import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  void _navigateToLogin() {
    controller.authController.clearError();
    if (Get.previousRoute == AppRoutes.login) {
      Get.back();
    } else {
      Get.offNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          onTap: _navigateToLogin,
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
                      const KostkuLogo(size: 46),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Buat Akun Kostku',
                              style: TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Mulai cari dan booking kost impianmu',
                              style: TextStyle(
                                color: KostkuColors.secondaryText,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                            label: 'Nama Lengkap',
                            hintText: 'Nadia Kusuma',
                            controller: controller.nameController,
                            validator: controller.validateName,
                          ),
                          const SizedBox(height: 14),
                          KostkuInputField(
                            label: 'Nomor Ponsel (WhatsApp)',
                            hintText: '+62 812-3456-7890',
                            controller: controller.phoneController,
                            keyboardType: TextInputType.phone,
                            validator: controller.validatePhone,
                          ),
                          const SizedBox(height: 14),
                          KostkuInputField(
                            label: 'Email',
                            hintText: 'nadia.kusuma@email.id',
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: controller.validateEmail,
                          ),
                          const SizedBox(height: 14),
                          Obx(
                            () => KostkuInputField(
                              label: 'Buat Kata Sandi',
                              hintText: 'Minimal 8 karakter',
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
                          const SizedBox(height: 14),
                          Obx(
                            () => InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => controller.toggleTerms(
                                !controller.agreedToTerms.value,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: controller.agreedToTerms.value,
                                      onChanged: controller.toggleTerms,
                                      activeColor: KostkuColors.espressoBrown,
                                      checkColor: Colors.white,
                                      side: const BorderSide(
                                        color: KostkuColors.secondaryText,
                                        width: 1.4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi Kostku.',
                                      style: TextStyle(
                                        color: KostkuColors.secondaryText,
                                        fontSize: 12.5,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Obx(() {
                            final termsErr = controller.termsError.value;
                            if (termsErr == null) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                termsErr,
                                style: const TextStyle(
                                  color: KostkuColors.errorText,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 20),
                          Obx(
                            () => KostkuPrimaryButton(
                              label: 'Daftar Sekarang',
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
                        'Sudah punya akun? ',
                        style: TextStyle(
                          color: KostkuColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: _navigateToLogin,
                        child: const Text(
                          'Masuk',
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
