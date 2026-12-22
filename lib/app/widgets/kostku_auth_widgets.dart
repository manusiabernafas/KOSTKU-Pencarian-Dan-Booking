import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/kostku_theme.dart';

/// Card putih gading berbingkai halus khas Kostku (radius 24).
class KostkuAuthCard extends StatelessWidget {
  final Widget child;

  const KostkuAuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: KostkuColors.ivoryCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: KostkuColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: KostkuColors.espressoBrown.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Input field krem lembut (#F3E6D3, radius 14) dengan label di atasnya.
class KostkuInputField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;

  const KostkuInputField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(14));
    const defaultBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: KostkuColors.cardBorder, width: 1),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: KostkuColors.espressoBrown,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
          style: const TextStyle(
            color: KostkuColors.espressoBrown,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: hintText,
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
            suffixIcon: suffixIcon,
            border: defaultBorder,
            enabledBorder: defaultBorder,
            focusedBorder: const OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: KostkuColors.caramelAccent,
                width: 1.4,
              ),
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
        ),
      ],
    );
  }
}

/// Tombol utama pill Espresso Brown (#2B1B12, radius 28).
class KostkuPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const KostkuPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: KostkuColors.espressoBrown,
          disabledBackgroundColor:
              KostkuColors.espressoBrown.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

/// Banner pesan error yang jelas di form autentikasi.
class KostkuErrorBanner extends StatelessWidget {
  final String message;

  const KostkuErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: KostkuColors.errorBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KostkuColors.errorBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: KostkuColors.errorText,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: KostkuColors.errorText,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper snackbar GetX bergaya Kostku untuk notifikasi keberhasilan.
void showKostkuSuccessSnackbar({
  required String title,
  required String message,
}) {
  if (Get.key.currentContext == null) return;
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: KostkuColors.espressoBrown,
    colorText: Colors.white,
    icon: const Icon(
      Icons.check_circle_rounded,
      color: Color(0xFF9BE7A8),
    ),
    margin: const EdgeInsets.all(16),
    borderRadius: 16,
    duration: const Duration(seconds: 3),
  );
}

/// Card status bergaya Kostku untuk Popup & Notifikasi aplikasi.
class KostkuStatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool isSecondaryButton;

  const KostkuStatusCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
    this.isSecondaryButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: KostkuColors.ivoryCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: KostkuColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: KostkuColors.espressoBrown.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBackground,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: KostkuColors.espressoBrown,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: KostkuColors.secondaryText,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          if (isSecondaryButton)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: KostkuColors.softCreamInput,
                  foregroundColor: KostkuColors.espressoBrown,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                    side: const BorderSide(color: KostkuColors.cardBorder),
                  ),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            KostkuPrimaryButton(
              label: buttonLabel,
              onPressed: onPressed,
            ),
        ],
      ),
    );
  }
}

/// Menampilkan popup status Kostku di tengah layar dengan GetX dialog.
///
/// Jika [autoDismissDuration] diisi, dialog akan otomatis tertutup setelah
/// durasi tersebut dan menjalankan [onConfirm] tanpa perlu diklik pengguna.
Future<void> showKostkuStatusDialog({
  required IconData icon,
  required Color iconColor,
  required Color iconBackground,
  required String title,
  required String message,
  required String buttonLabel,
  required VoidCallback onConfirm,
  bool isSecondaryButton = false,
  Duration? autoDismissDuration,
}) async {
  if (Get.key.currentContext == null) {
    onConfirm();
    return;
  }

  var hasHandled = false;
  Timer? autoDismissTimer;

  void handleConfirm() {
    if (hasHandled) return;
    hasHandled = true;
    autoDismissTimer?.cancel();
    if (Get.isDialogOpen ?? false) {
      Get.back<void>();
    }
    onConfirm();
  }

  if (autoDismissDuration != null) {
    autoDismissTimer = Timer(autoDismissDuration, handleConfirm);
  }

  try {
    await Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: KostkuStatusCard(
            icon: icon,
            iconColor: iconColor,
            iconBackground: iconBackground,
            title: title,
            message: message,
            buttonLabel: buttonLabel,
            isSecondaryButton: isSecondaryButton,
            onPressed: handleConfirm,
          ),
        ),
      ),
      barrierDismissible: false,
    );
  } finally {
    autoDismissTimer?.cancel();
  }
}
