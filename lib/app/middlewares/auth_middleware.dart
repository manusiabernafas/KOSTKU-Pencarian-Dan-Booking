import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';

/// Middleware GetX untuk melindungi rute yang memerlukan sesi login aktif.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final isLoggedIn = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().isAuthenticated;

    if (!isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

/// Middleware GetX khusus peran Pemilik Kost (Admin), misalnya untuk akses
/// menu inspeksi database SQLite.
class AdminMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final isAdmin = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().userRole.value == KostkuRole.admin;

    if (!isAdmin) {
      return const RouteSettings(name: AppRoutes.home);
    }
    return null;
  }
}
