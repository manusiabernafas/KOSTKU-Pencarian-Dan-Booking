import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  void _navigateBack() {
    controller.authController.clearError();
    if (Get.previousRoute.isNotEmpty) {
      Get.back<void>();
    } else {
      Get.offNamed(AppRoutes.roleSelection);
    }
  }

  void _navigateToLogin() {
    controller.authController.clearError();
    if (Get.previousRoute == AppRoutes.login) {
      Get.back<void>();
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Obx(() {
                final currentRole = controller.role.value;
                final isAdmin = controller.isAdmin;

                return Column(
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
                        Expanded(
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: currentRole.badgeBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    currentRole.badgeIcon,
                                    size: 14,
                                    color: currentRole.badgeForeground,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    currentRole.label,
                                    style: TextStyle(
                                      color: currentRole.badgeForeground,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 42),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const KostkuLogo(size: 46),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAdmin
                                    ? 'Daftar Pemilik Kost'
                                    : 'Buat Akun Pencari Kost',
                                style: const TextStyle(
                                  color: KostkuColors.espressoBrown,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isAdmin
                                    ? 'Kelola properti kost dan terima booking lebih cepat.'
                                    : 'Mulai cari dan booking kost impianmu.',
                                style: const TextStyle(
                                  color: KostkuColors.secondaryText,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    KostkuAuthCard(
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Builder(
                              builder: (_) {
                                final err =
                                    controller.authController.errorMessage.value;
                                if (err == null || err.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: KostkuErrorBanner(message: err),
                                );
                              },
                            ),
                            KostkuInputField(
                              label: isAdmin
                                  ? 'Nama Pemilik / Pengelola'
                                  : 'Nama Lengkap',
                              hintText: isAdmin
                                  ? 'Hendra Wijaya'
                                  : 'Nadia Kusuma',
                              controller: controller.nameController,
                              validator: controller.validateName,
                            ),
                            if (isAdmin) ...[
                              const SizedBox(height: 14),
                              KostkuInputField(
                                label: 'Nama Properti Kost',
                                hintText: 'Kost Harmoni Residence',
                                controller: controller.propertyNameController,
                                validator: controller.validatePropertyName,
                              ),
                            ],
                            const SizedBox(height: 14),
                            KostkuInputField(
                              label: 'Nomor Ponsel (WhatsApp)',
                              hintText: isAdmin
                                  ? '+62 813-5678-5432'
                                  : '+62 812-3456-7890',
                              controller: controller.phoneController,
                              keyboardType: TextInputType.phone,
                              validator: controller.validatePhone,
                            ),
                            const SizedBox(height: 14),
                            KostkuInputField(
                              label: 'Email',
                              hintText: isAdmin
                                  ? 'admin@kostku.id'
                                  : 'nadia.kusuma@email.id',
                              controller: controller.emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: controller.validateEmail,
                            ),
                            const SizedBox(height: 14),
                            KostkuInputField(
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
                            const SizedBox(height: 14),
                            InkWell(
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
                                  Expanded(
                                    child: Text(
                                      isAdmin
                                          ? 'Saya menyetujui Syarat & Ketentuan Mitra Pemilik KostKu.'
                                          : 'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi Kostku.',
                                      style: const TextStyle(
                                        color: KostkuColors.secondaryText,
                                        fontSize: 12.5,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (controller.termsError.value != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  controller.termsError.value!,
                                  style: const TextStyle(
                                    color: KostkuColors.errorText,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 20),
                            KostkuPrimaryButton(
                              label: isAdmin
                                  ? 'Daftar Sebagai Pemilik'
                                  : 'Daftar Sekarang',
                              isLoading:
                                  controller.authController.isLoading.value,
                              onPressed: controller.submit,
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
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
