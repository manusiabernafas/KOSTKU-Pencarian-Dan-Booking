import 'package:get/get.dart';
import '../routes/app_routes.dart';
import 'auth_controller.dart';

/// Controller untuk SplashView yang memeriksa token tersimpan di FlutterSecureStorage.
class SplashController extends GetxController {
  final Duration splashDelay;

  SplashController({
    this.splashDelay = const Duration(milliseconds: 1600),
  });

  @override
  void onReady() {
    super.onReady();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    final authController = Get.find<AuthController>();
    final results = await Future.wait<dynamic>([
      authController.checkAuthStatus(),
      Future<void>.delayed(splashDelay),
    ]);

    final hasToken = results[0] as bool;
    if (hasToken) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.welcome);
    }
  }
}
