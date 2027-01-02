import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/controllers/auth_controller.dart';
import 'app/controllers/settings_controller.dart';
import 'app/data/kost_database_helper.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/kostku_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init dilewati: $e');
  }
  KostDatabaseHelper.initDatabaseFactory();
  await GetStorage.init();
  Get.put(SettingsController());
  Get.put(AuthController(), permanent: true);

  final isDark = GetStorage().read('isDarkMode') ?? false;

  runApp(
    GetMaterialApp(
      title: 'Kostku',
      debugShowCheckedModeBanner: false,
      theme: KostkuTheme.lightTheme,
      darkTheme: KostkuTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    ),
  );
}
