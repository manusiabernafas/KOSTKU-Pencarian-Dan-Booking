import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/forgot_password_controller.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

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
                          onTap: () => Get.back<void>(),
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
                          'Pemulihan Akun',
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
                  const SizedBox(height: 56),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFF6E7D7),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: KostkuColors.caramelAccent,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Lupa Kata Sandi?',
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Masukkan email atau nomor WhatsApp yang terdaftar di KostKu. Kami akan mengirimkan kode OTP untuk membuat kata sandi baru.',
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 26),
                  KostkuAuthCard(
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        children: [
                          KostkuInputField(
                            label: 'Email atau Nomor WhatsApp',
                            hintText: 'nadia.kusuma@email.id',
                            controller: controller.contactController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            validator: controller.validateContact,
                            onFieldSubmitted: (_) => controller.submit(),
                          ),
                          const SizedBox(height: 20),
                          Obx(
                            () => KostkuPrimaryButton(
                              label: 'Kirim Kode OTP',
                              isLoading: controller.isSubmitting.value,
                              onPressed: controller.submit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Masih mengalami kendala? ',
                        style: TextStyle(
                          color: KostkuColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => showKostkuSuccessSnackbar(
                          title: 'CS KostKu',
                          message:
                              'Hubungi WhatsApp CS KostKu di +62 811-0000-1234.',
                        ),
                        child: const Text(
                          'Hubungi CS KostKu',
                          style: TextStyle(
                            color: KostkuColors.caramelAccent,
                            fontSize: 13,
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
