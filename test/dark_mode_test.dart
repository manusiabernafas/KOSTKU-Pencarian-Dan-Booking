import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_nav_app/app/controllers/auth_controller.dart';
import 'package:get_nav_app/app/controllers/kost_controller.dart';
import 'package:get_nav_app/app/controllers/settings_controller.dart';
import 'package:get_nav_app/app/models/kostku_role.dart';
import 'package:get_nav_app/app/theme/kostku_theme.dart';
import 'package:get_nav_app/app/views/home_view.dart';

class _TestSettingsController extends SettingsController {
  @override
  // ignore: must_call_super
  void onInit() {
    // Hindari akses GetStorage di headless widget test.
  }

  @override
  void toggleTheme(bool value) {
    isDark.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
    Get.reset();
    final auth = AuthController();
    auth.token.value = 'test-token';
    auth.userName.value = 'nukhi';
    auth.userEmail.value = 'nukhi@gmail.com';
    auth.userRole.value = KostkuRole.admin;
    Get.put<AuthController>(auth, permanent: true);
    Get.put<SettingsController>(_TestSettingsController(), permanent: true);
    Get.put<KostController>(
      KostController(
        autoFetchLocation: false,
        enableLocalStorage: false,
      ),
      permanent: true,
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
      'Mode Gelap di tab Profil mengubah latar belakang ke gelap dan menjaga teks tetap kontras terbaca',
      (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        darkTheme: KostkuTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const HomeView(),
      ),
    );
    await tester.pumpAndSettle();

    // Pindah ke tab Profil
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    // Sebelum dark mode: scaffold warmCream, teks espressoBrown
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, KostkuColors.warmCream);

    // Aktifkan Mode Gelap
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Sesudah dark mode: scaffold berubah gelap & teks profil terang (bukan putih di atas putih!)
    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(darkScaffold.backgroundColor, KostkuColors.darkBackground);

    for (final label in [
      'Lokasi GPS Saat Ini',
      'Peta Lokasi Kost Surabaya',
      'Lihat Database SQLite',
      'Mode Gelap',
    ]) {
      final textWidget = tester.widget<Text>(find.text(label));
      expect(textWidget.style?.color, KostkuColors.darkPrimaryText);
    }

    // Pastikan card menu memakai warna surface gelap
    final cardMaterial = tester
        .widgetList<Material>(find.byType(Material))
        .where((m) => m.color == KostkuColors.darkSurface);
    expect(cardMaterial, isNotEmpty);
  });
}
