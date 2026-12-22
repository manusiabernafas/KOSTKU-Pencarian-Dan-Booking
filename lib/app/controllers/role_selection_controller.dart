import 'package:get/get.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';

/// Controller halaman Pilih Peran Anda (Langkah 1 dari 2 sebelum Register).
class RoleSelectionController extends GetxController {
  final selectedRole = KostkuRole.user.obs;

  void selectRole(KostkuRole role) {
    selectedRole.value = role;
  }

  void continueToRegister() {
    Get.toNamed(
      AppRoutes.register,
      arguments: {'role': selectedRole.value},
    );
  }
}
