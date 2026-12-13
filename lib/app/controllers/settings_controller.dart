import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsController extends GetxController {
  final _box = GetStorage();
  static const _key = 'isDarkMode';

  final isDark = false.obs;

  @override
  void onInit() {
    super.onInit();
    isDark.value = _box.read(_key) ?? false;
  }

  void toggleTheme(bool value) {
    isDark.value = value;
    _box.write(_key, value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }
}