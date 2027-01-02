import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';
import '../widgets/kostku_logo.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  void _navigateBack() {
    controller.authController.clearError();
    if (Get.previousRoute == AppRoutes.welcome) {
      Get.back<void>();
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
                    'Masuk ke akun KostKu untuk kelola pesanan dan\nkost favoritmu.',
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
                            label: 'Email atau Nomor Ponsel',
                            hintText: 'eve.holt@reqres.in',
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: controller.validateEmail,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Kata Sandi',
                                style: TextStyle(
                                  color: KostkuColors.espressoBrown,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  controller.authController.clearError();
                                  Get.toNamed(AppRoutes.forgotPassword);
                                },
                                child: const Text(
                                  'Lupa Kata Sandi?',
                                  style: TextStyle(
                                    color: KostkuColors.caramelAccent,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Obx(
                            () => _PasswordFieldOnly(
                              controller: controller.passwordController,
                              obscureText: controller.obscurePassword.value,
                              validator: controller.validatePassword,
                              onToggleVisibility:
                                  controller.togglePasswordVisibility,
                              onSubmitted: (_) => controller.submit(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Obx(
                            () => Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                const Text(
                                  'Peran akun:',
                                  style: TextStyle(
                                    color: KostkuColors.secondaryText,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                _RoleToggleChip(
                                  label: KostkuRole.user.shortLabel,
                                  selected: controller.selectedRole.value ==
                                      KostkuRole.user,
                                  onTap: () =>
                                      controller.selectRole(KostkuRole.user),
                                ),
                                _RoleToggleChip(
                                  label: KostkuRole.admin.shortLabel,
                                  selected: controller.selectedRole.value ==
                                      KostkuRole.admin,
                                  onTap: () =>
                                      controller.selectRole(KostkuRole.admin),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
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
                          Get.toNamed(
                            AppRoutes.register,
                            arguments: {'role': controller.selectedRole.value},
                          );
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

class _PasswordFieldOnly extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final String? Function(String?) validator;
  final VoidCallback onToggleVisibility;
  final void Function(String) onSubmitted;

  const _PasswordFieldOnly({
    required this.controller,
    required this.obscureText,
    required this.validator,
    required this.onToggleVisibility,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(14));
    const defaultBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: KostkuColors.cardBorder, width: 1),
    );

    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.done,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      style: const TextStyle(
        color: KostkuColors.espressoBrown,
        fontSize: 14.5,
      ),
      decoration: InputDecoration(
        hintText: 'Masukkan kata sandi',
        hintStyle: TextStyle(
          color: KostkuColors.secondaryText.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        filled: true,
        fillColor: KostkuColors.softCreamInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        suffixIcon: IconButton(
          onPressed: onToggleVisibility,
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: KostkuColors.secondaryText,
            size: 20,
          ),
        ),
        border: defaultBorder,
        enabledBorder: defaultBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: KostkuColors.caramelAccent, width: 1.4),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: KostkuColors.errorText, width: 1.2),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: KostkuColors.errorText, width: 1.4),
        ),
      ),
    );
  }
}

class _RoleToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? KostkuColors.espressoBrown
              : KostkuColors.softCreamInput,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? KostkuColors.espressoBrown
                : KostkuColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : KostkuColors.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
